using System;
using System.Data;
using System.Globalization;
using System.IO;
using System.Text.RegularExpressions;
using BMMSDAL;

namespace BMMSBAL
{
    /// <summary>
    /// Step LR1 (BMMS-Fix-LogRetention-Step60.sql): how many days the error log files
    /// (Log\yyyy_MM_dd_ErrorLog.txt) and the monthly page access log files
    /// (App_Data\PageAccessLog-yyyy-MM.txt) are kept. One App_Setting row, LogRetentionDays,
    /// 30 to 730, default 90; changed on System Settings by an Admin.
    ///
    /// The log writers never call the database. The value is read once when the application
    /// starts (Global.asax Application_Start) and set again after a save on System Settings.
    ///   - Row missing, or not a whole number from 30 to 730: 90.
    ///   - Database not readable at start: the value stays unknown and no file is deleted,
    ///     until a later read succeeds (the next application start or a save).
    ///
    /// Each log runs its clean-up once per calendar day, after it has written its first line of
    /// that day. Only files directly in the log's own folder whose name matches the exact
    /// pattern are looked at; the date is read from the name. A failed clean-up never throws.
    /// </summary>
    public static class LogRetention
    {
        public const string SettingCode = "LogRetentionDays";
        public const int DefaultDays = 90;
        public const int MinDays = 30;
        public const int MaxDays = 730;

        // 0: not known (the database could not be read): nothing is deleted
        private static volatile int days = 0;

        // The day each log last ran its clean-up (each is read and set under its writer's own lock)
        private static DateTime errorLogCleanedOn = DateTime.MinValue;
        private static DateTime accessLogCleanedOn = DateTime.MinValue;

        // The exact names the writers make; [0-9] and not \d (\d also matches other digits)
        private static readonly Regex ErrorLogName =
            new Regex("^([0-9]{4})_([0-9]{2})_([0-9]{2})_ErrorLog\\.txt$", RegexOptions.CultureInvariant);
        private static readonly Regex AccessLogName =
            new Regex("^PageAccessLog-([0-9]{4})-([0-9]{2})\\.txt$", RegexOptions.CultureInvariant);

        /// <summary>The days in use; 0 while the value is not known.</summary>
        public static int Days
        {
            get { return days; }
        }

        public static bool IsValid(int Days)
        {
            return Days >= MinDays && Days <= MaxDays;
        }

        /// <summary>The value of the row as BMMS uses it: a whole number from 30 to 730, otherwise 90.</summary>
        public static int ParseOrDefault(string Value)
        {
            int parsed;
            if (Value != null
                && int.TryParse(Value.Trim(), NumberStyles.None, CultureInfo.InvariantCulture, out parsed)
                && IsValid(parsed))
                return parsed;
            return DefaultDays;
        }

        /// <summary>Reads the row (Application_Start). Never throws.</summary>
        public static void Load()
        {
            try
            {
                DataTable dt = UtilitiesDB.GetAppSetting(SettingCode);
                days = dt.Rows.Count == 0 ? DefaultDays : ParseOrDefault(Convert.ToString(dt.Rows[0]["SettingValue"]));
            }
            catch (Exception ex)
            {
                // The value stays as it was (unknown after a start): no file is deleted until a later read.
                // WriteErrorLog never calls the database.
                Utilities.WriteErrorLog("LogRetention", "Load",
                    "The setting " + SettingCode + " could not be read; the clean-up of old log files is paused until the site "
                    + "starts again or the setting is saved. " + ex.ToString());
            }
        }

        /// <summary>After a successful save on System Settings.</summary>
        public static void Set(int Days)
        {
            if (IsValid(Days))
                days = Days;
        }

        /// <summary>Called by Utilities.WriteErrorLog under its lock, after the line is written.</summary>
        internal static void AfterErrorLogLine(string Folder)
        {
            try
            {
                DateTime today = DateTime.Today;
                int keep = days;
                if (keep == 0 || errorLogCleanedOn == today)
                    return;

                errorLogCleanedOn = today;
                Clean(Folder, ErrorLogName, false, today, keep);
            }
            catch (Exception)
            {
                // A failed clean-up never stops the log
            }
        }

        /// <summary>Called by PageAccessModule under its lock, after the line is written.</summary>
        public static void AfterPageAccessLogLine(string Folder)
        {
            try
            {
                DateTime today = DateTime.Today;
                int keep = days;
                if (keep == 0 || accessLogCleanedOn == today)
                    return;

                accessLogCleanedOn = today;
                Clean(Folder, AccessLogName, true, today, keep);
            }
            catch (Exception)
            {
                // A failed clean-up never stops the log
            }
        }

        /// <summary>The monthly page access log file name for a time: PageAccessLog-yyyy-MM.txt.</summary>
        public static string PageAccessLogFileName(DateTime At)
        {
            return "PageAccessLog-" + At.ToString("yyyy-MM", CultureInfo.InvariantCulture) + ".txt";
        }

        // Deletes the files of one folder (not its subfolders) whose name matches the pattern and whose
        // last day is before today minus Keep days. A monthly file's last day is the last day of its month.
        private static void Clean(string Folder, Regex Pattern, bool Monthly, DateTime Today, int Keep)
        {
            if (string.IsNullOrEmpty(Folder) || !Directory.Exists(Folder))
                return;

            DateTime cutoff = Today.AddDays(-Keep);

            foreach (string path in Directory.EnumerateFiles(Folder, "*", SearchOption.TopDirectoryOnly))
            {
                try
                {
                    Match m = Pattern.Match(Path.GetFileName(path));
                    if (!m.Success)
                        continue;

                    DateTime lastDay;
                    string text = Monthly
                        ? m.Groups[1].Value + "-" + m.Groups[2].Value + "-01"
                        : m.Groups[1].Value + "-" + m.Groups[2].Value + "-" + m.Groups[3].Value;
                    if (!DateTime.TryParseExact(text, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out lastDay))
                        continue;
                    if (Monthly)
                        lastDay = lastDay.AddMonths(1).AddDays(-1);

                    if (lastDay >= cutoff)
                        continue;

                    // Never a link or a junction, and never a folder
                    FileAttributes attributes = File.GetAttributes(path);
                    if ((attributes & (FileAttributes.ReparsePoint | FileAttributes.Directory)) != 0)
                        continue;

                    File.Delete(path);
                }
                catch (Exception)
                {
                    // A file in use or not deletable is left for another day
                }
            }
        }
    }
}
