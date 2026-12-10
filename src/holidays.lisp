(in-package #:cl-stack-calendar-l10n)

(defstruct holiday-row
  code
  country
  name)

(defun %country-display-name (code calendar)
  (declare (ignore calendar))
  (or (country-label code) code))

(defun %code-holiday-row (code date)
  "HOLIDAY-ROW of CODE on DATE, NIL on an ordinary day, :UNCOVERED when there
is no answer: no calendar for CODE, or DATE outside its years."
  (handler-case
      (let ((cal (cal:country-calendar code)))
        (multiple-value-bind (hit name) (cal:holiday-p cal date)
          (when hit
            (make-holiday-row :code code
                              :country (%country-display-name code cal)
                              :name (or name "holiday")))))
    (cal:calendar-not-found () :uncovered)
    (cal:calendar-out-of-range () :uncovered)))

(defun holidays-on (date country-codes)
  "HOLIDAY-ROW list for DATE in COUNTRY-CODES (ISO alpha-2, aliases such as TP
too). Codes with no answer for DATE are skipped: no calendar, or DATE's year
outside the calendar's coverage (CAL:CALENDAR-OUT-OF-RANGE). Second value:
those codes, upcased, in order. Other conditions pass through."
  (let ((rows '())
        (uncovered '()))
    (dolist (raw country-codes)
      (let* ((code (string-upcase raw))
             (row (%code-holiday-row code date)))
        (case row
          ((nil))
          (:uncovered (push code uncovered))
          (t (push row rows)))))
    (values (nreverse rows) (nreverse uncovered))))
