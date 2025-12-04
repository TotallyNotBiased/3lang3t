;; some helper functions

(defun enable-raw-mode ()
  (uiop:run-program "stty -icanon -echo min 1 time 0" :output nil)) 
  ; give us instant input

(defun disable-raw-mode ()
  (uiop:run-program "stty icanon echo" :output nil)) 
  ; turn it off

(defun clear-screen ()
    (format t "~C[H~C[2J" #\Esc #\Esc)) ; this series of characters clears the terminal

(defun handle-input ()
  (let ((key (read-char-no-hang)))
    (case key
      (#\w '(:up))
      (#\s '(:down))
      (#\a '(:left))
      (#\d '(:right))
      (#\Newline '(:select))
      (#\Space   '(:select))
      (t nil))))

(defun print-board (board player cursor-row cursor-col blink-state)
    (clear-screen) ; call the function we made earlier
    (dotimes (row 3) ; do this three times (and row is incremented per loop)
        (dotimes (col 3) ; do this three times (and col is incremented per loop)
            (let ((cell (aref board row col))
                  (is-cursor (and (= row cursor-row) (= col cursor-col)))) ; reference the array at our current row/col value
                ((cond
                    ;; case 1: cursor is here
                    (is-cursor
                        (if blink-on
                           ;; blink on? then draw brackets
                           (format t "[~a]" player)
                           ;; blink off? then draw normally
                           (format t " ~a " player)))
                    ;; case 2: no cursor, just print value or empty space
                    (t (format t " ~a " (if cell cell " "))))
          
        ;; print vertical separator after the first two
        (when (< col 2) (format t "|"))))
    
    ;; row separators
    (format t "~%") ;; newline
    (when (< row 2) (format t "-----------~%"))))) ; line after the first two

(defun play-game
    (let ((board (make-array '(3 3) :initial-element nil)) ; in this scope, create a 3x3 board
          (player 'x) ; and a player, with data 'x'
          (cursor-row 0)
          (cursor-col 0)
          (blink-state t) ; is the cursor visible right now?
          (frame-count 0)) 
        
        (loop ; we do this forever until we break out of the loop:

            (print-board board player cursor-row cursor-col blink-state)
            (sleep 0.05) ; chill out for a bit

            (let ((action (handle-input)))
                (case (first action)
                    (:up    (setf cursor-row (max 0 (1- cursor-row))))
                    (:down  (setf cursor-row (min 2 (1+ cursor-row))))
                    (:left  (setf cursor-col (max 0 (1- cursor-col))))
                    (:right (setf cursor-col (min 2 (1+ cursor-col))))
                    (:select 
            ;; Logic to place the X or O at (aref board cursor-row cursor-col)
            (return-from loop-name) ;; or break to next player
            )))
    
            (setf player (if (eq player 'x) 'o 'x)))))

(defun main ()
  (enable-raw-mode)
  (unwind-protect ; even if we crash
       (play-game)      
    (disable-raw-mode))) ; we still run the code

(main)

