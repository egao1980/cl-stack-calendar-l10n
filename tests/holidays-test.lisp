(in-package #:cl-stack-calendar-l10n/tests)

(deftest us-independence-day
  (let* ((date (dt:make-date 2024 7 4))
         (rows (holidays-on date '("US"))))
    (ok (= 1 (length rows)))
    (ok (string= "US" (holiday-row-code (first rows))))
    (ok (search "Independence" (holiday-row-name (first rows))))))

(deftest germany-unity-day
  (let ((rows (holidays-on (dt:make-date 2024 10 3) '("DE"))))
    (ok (plusp (length rows)))
    (ok (string= "DE" (holiday-row-code (first rows))))))

(deftest ordinary-weekday-no-us-holiday
  (ok (null (holidays-on (dt:make-date 2024 7 2) '("US")))))

(deftest report-includes-holiday-hits
  (let ((r (build-report :datetime "2024-07-04"
                         :timezone "America/New_York"
                         :locales "en"
                         :countries "US"
                         :calendars "gregorian")))
    (ok (plusp (length (report-holiday-rows r))))
    (ok (string= "US" (holiday-row-code (first (report-holiday-rows r)))))))

;;; Coverage (cl-stack-calendars 0.71.0, #11): a year a calendar does not
;;; cover is "no answer", reported as the second value.

(deftest no-corpus-code-covered-year
  ;; BT: Home Ministry lists 2016-17 and 2025-26 only, no corpus.
  (multiple-value-bind (rows uncovered) (holidays-on (dt:make-date 2025 1 2) '("BT"))
    (ok (= 1 (length rows)))
    (ok (string= "Bhutan" (holiday-row-country (first rows))))
    (ok (null uncovered)))
  (multiple-value-bind (rows uncovered) (holidays-on (dt:make-date 2025 1 3) '("BT"))
    (ok (null rows))
    (ok (null uncovered))))

(deftest no-corpus-code-uncovered-year
  (multiple-value-bind (rows uncovered) (holidays-on (dt:make-date 2020 1 2) '("bt"))
    (ok (null rows))
    (ok (equal '("BT") uncovered))))

(deftest partial-coverage-corpus-fallback
  ;; BZ: rule calendar from 2020; the corpus answers 2015.
  (multiple-value-bind (rows uncovered) (holidays-on (dt:make-date 2015 9 21) '("BZ"))
    (ok (= 1 (length rows)))
    (ok (search "Independence" (holiday-row-name (first rows))))
    (ok (null uncovered))))

(deftest mixed-covered-and-uncovered
  (multiple-value-bind (rows uncovered)
      (holidays-on (dt:make-date 2003 1 1) '("US" "TL" "BT" "XX"))
    (ok (equal '("US") (mapcar #'holiday-row-code rows)))
    (ok (equal '("TL" "BT" "XX") uncovered))))

(deftest alias-code
  ;; TP (East Timor) names TL's calendar; Restoration of Independence Day.
  (multiple-value-bind (rows uncovered) (holidays-on (dt:make-date 2024 5 20) '("TP"))
    (ok (= 1 (length rows)))
    (ok (string= "TP" (holiday-row-code (first rows))))
    (ok (string= "Timor-Leste" (holiday-row-country (first rows))))
    (ok (null uncovered)))
  (multiple-value-bind (rows uncovered) (holidays-on (dt:make-date 2003 5 20) '("TP"))
    (ok (null rows))
    (ok (equal '("TP") uncovered))))

(deftest new-country-labels
  (loop for (code name) in '(("WS" "Samoa") ("MO" "Macao") ("TL" "Timor-Leste")
                             ("MH" "Marshall Islands") ("TV" "Tuvalu") ("FM" "Micronesia")
                             ("PW" "Palau") ("SB" "Solomon Islands") ("KI" "Kiribati")
                             ("NR" "Nauru") ("MV" "Maldives") ("BT" "Bhutan"))
        do (ok (string= name (country-label code)) code))
  (ok (string= "Timor-Leste" (country-label "tp")))
  (ok (string= "United States" (country-label "US")))
  (ok (string= "QQ" (country-label "qq"))))

(deftest report-lists-uncovered-codes
  (let* ((r (build-report :datetime "2003-01-01" :timezone "UTC" :locales "en"
                          :countries "US,TL" :calendars "gregorian"))
         (out (with-output-to-string (s) (print-report r s))))
    (ok (equal '("TL") (report-holiday-uncovered r)))
    (ok (search "no data for this date: TL" out))
    (ok (search "checked 1 country" out))))

(deftest report-for-no-locale-country
  ;; The #11 case: --countries TL with a 2003 date.
  (let ((r (build-report :datetime "2003-01-01" :timezone "UTC"
                         :countries "TL" :calendars "gregorian")))
    (ok (null (report-holiday-rows r)))
    (ok (equal '("TL") (report-holiday-uncovered r)))))
