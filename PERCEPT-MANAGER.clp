;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;;  PERCEPT-MANAGER
;;
;;  Current percepts manipulation
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;
;-------Delete prior percepts ------------
;
(defrule PERCEPT-MANAGER::hk-ag_percepts
    (tic) ; to avoid deleting newly added percepts
    ?fp <- (ag_percept (percept_pname ?pn) (percept_pval ?pv))
=> 
    (if (eq ?*sim-in-debug* TRUE) then (printout t "    <D>hk-ag_percepts retract " ?pn " " ?pv crlf))
    (retract ?fp)
)

;
;-------Trecere la ciclul de timp urmator si adaugarea la WM a perceptii din acest ciclu------------
;
(defrule PERCEPT-MANAGER::advance-time-percepts
    (declare (salience -95)) ; executata dupa stergerea perceptiilor anterioare
    ?tc <- (tic) ; pentru a nu intra in bucla infinita
    ?tp <- (timp (valoare ?t))
=>
    (if (eq ?*sim-in-debug* TRUE) then (printout t "<D>PERCEPT-MANAGER: advance-time-percepts (+ stergere tic)" crlf))
    (bind ?nt (+ 1 ?t))
    ; Inainte de primul cadru se afiseaza scena rulata: directorul de
    ; perceptii si titlul din scenes/scenariul N (prima linie)
    (if (= ?t 0)
     then (bind ?n (sub-string 17 (- (str-length ?*perceptsDir*) 1) ?*perceptsDir*))
          (printout t "   ===================================================" crlf)
          (if (open (str-cat "scenes/scenariul " ?n) descriere-scena "r")
           then (printout t "   " (readline descriere-scena) crlf)
                (close descriere-scena)
           else (printout t "   SCENA " ?n crlf))
          (printout t "   perceptii din " ?*perceptsDir* crlf)
          (printout t "   ===================================================" crlf))
    (bind ?fisier (str-cat ?*perceptsDir* "t" ?nt ".clp"))
    (retract ?tp)
    (assert (timp (valoare ?nt)))
    (retract ?tc) ; pentru a nu intra in bucla infinita
    ; Fisierul cadrului se incarca doar daca exista. Dupa ultimul cadru nu mai
    ; exista, deci nu se incarca nimic si AGENT::end_of_scene opreste scena
    ; (fara mesajul de eroare ARGACCES3 de la load-facts).
    (if (open ?fisier cadru-perceptii "r")
     then (close cadru-perceptii)
          (printout t "   PERCEPT-MANAGER: timp = " ?nt crlf)
          (load-facts ?fisier))
;    (printout t "   DRIVER-AGENT: facts: " crlf)
;    (facts AGENT)
)
