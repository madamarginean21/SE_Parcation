(clear)
(printout t "---NEW-------------------------------" crlf)
(load "headers.clp")
(load "MAIN-rules.clp")
(load "PERCEPT-MANAGER.clp")
(load "AddMomentBelifsGetStartTime.clp")
(load "DRIVER-AGENT.clp")
(load "TellDeleteMomentBelifsGetEndTime.clp")
(load "initials.clp")
(load "maneuverValidityASK.clp")
(reset)
; La final, statistics afiseaza cate reguli s-au activat in toata scena.
; (time) are rezolutie de 1 secunda in FuzzyCLIPS pe Windows, deci timpul
; total al scenei (cateva ms) se masoara din afara, cu masoara_timp.ps1.
(watch statistics)
(run ?*totalNrRules*)
(unwatch statistics)
(printout t "   Timpul in ms: iesiti cu (exit) si rulati in terminal:" crlf)
(printout t "   powershell -ExecutionPolicy Bypass -File masoara_timp.ps1" crlf)

