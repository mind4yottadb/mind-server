;#################################################################
;#                                                               #
;# Copyright (c) 2025 DnaSoft B.V. and/or its subsidiaries.      #
;# All rights reserved.                                          #
;#                                                               #
;#   This source code contains the intellectual property         #
;#   of its copyright holder(s), and is made available           #
;#   under a license.  If you do not know the terms of           #
;#   the license, please stop and do not read further.           #
;#                                                               #
;#################################################################
;
start(params)
	; global variables
	new %mindVersion,%mindParams
	new %mindLogNONE,%mindLogSESSIONS,%mindLogCOMMANDS,%mindLogTIMINGS
	new ret,iy,tlsStatus
	new %mindCRLF,LF
	;
	; store $principal
	set zpout=$principal
	;
	write !
	;
	; init terminal
	do set^%mindTerminal
	;
	; init logger
	do initialize^%mindLogger
	;
	; set current version
	set %mindVersion=$$getVersion^%mindVersion()
	;
	; init %mindParams defaults
	set %mindParams("protocol")="TCP"                                   ; current transport protocol in action
	set %mindParams("port")=10000                                       ; TCP port
	set %mindParams("min")=80                                           ; INTERNAL: TCP port min value
	set %mindParams("max")=49151                                        ; INTERNAL: TCP port max value
	set %mindParams("udsBasePath")="$ydb_dist/plugin/etc/mind/"         ; INTERNAL: default base path for UDS
	set %mindParams("udsFile")="mindm"                                  ; default file for UDS
	set %mindParams("useTls")=0                                         ; TLS flag
	set %mindParams("tlsInstalled")=0                                   ; INTERNAL: true if tls is installed
	set %mindParams("socketZbfsize")=4096                               ; YDB internal socket receive buffer size. 1024 - 1048576
	set %mindParams("socketZibfsize")=4096                              ; TCP stack receive buffer 1024 - /proc/sys/net/core/rmem_max
	set %mindParams("socketNagle")=0                                    ; Socket nagle algorithm
	set %mindParams("socketPoolInterval")=1                             ; Socket pool interval 1 - 900
	set %mindParams("stringifyMRecordLength")=16384                     ; Stringify M record length
	set %mindParams("consoleWidth")=132                                 ; the width of the log console line. Does NOT apply to log files
	set %mindParams("logLevel")=$$convertLevel^%mindLogger("commands")  ; current log level
	set %mindParams("logFile")=""                                       ; log file, if present
	set %mindParams("logDevice")=""                                     ; Linux device to be used for logging
	set %mindParams("userApiDir")="$ydb_dist/plugin/etc/mind/uApi"      ; uApi directory (where json and, optionally, m files are)
	set %mindParams("uApiShowFull")=0                                   ; true of display full uApi info on startup
	set %mindParams("uApi")=""                                          ; INTERNAL: JDOM of uApi file. AFTER LOGIN get re-merged to current file
	set %mindParams("uApiJson")=""                                      ; INTERNAL: JSON of uApi file (to be sent to clients)
	set %mindParams("uApiServer")=""                                    ; INTERNAL: uApi server configuration sub-leg "vars", "map","code" and "hooks",then file,
	set %mindParams("uApiDataTypes")=",string,int,float,boolean,object,null,varByRef,json," ; INTERNAL:
	set %mindParams("uApiPropsDataTypes")=",string,int,float,boolean,"  ; INTERNAL:
	set %mindParams("usersFile")="$ydb_dist/plugin/etc/mind/users.json" ; the file that contains users
	set %mindParams("zio")=$principal                                   ; INTERNAL: $principal
	set %mindParams("dumpRequest")=0                                    ; option dumpRequest
    set %mindParams("dumpResponse")=0                                   ; option dumpResponse
	set %mindParams("stats")=0                                          ; 0: off 1: only commands totals 2: break down commands stats
	set %mindParams("lstats")=""                                        ; INTERNAL: holds the local statistics
	set %mindParams("errorDump")=1                                      ; 0: none 1: only $Zstatus, 2: full
	set %mindParams("initOnly")=0                                       ; if true, it will quit after login
	set %mindParams("serverInfo")=""                                    ; INTERNAL: get infos pre-populated, to speed up login
	set %mindParams("zroutines")=""                                     ; INTERNAL: original $zroutines, to restore after testing .so and M files
	set %mindParams("serverPid")=""                                     ; INTERNAL: process Id of the MIND server
	set %mindParams("idleTimeout")=0                                    ; number of MINUTES of inactivity on the socket before to suicide
	set %mindParams("idleTimeout","ut")=0                               ; INTERNAL: $zut/1E6, internally used by idleTimeout
	set %mindParams("idleTimeout","socketTimeout")=60                   ; INTERNAL: number of SECONDS to timeout and trigger the ticker
	set %mindParams("sigusr2")=0                                        ; INTERNAL: true if SIGUSR2 can be processed
	set %mindParams("pool","pids")=""                                   ; INTERNAL: only on devOps session: contains a list of the pool PIDs
	set %mindParams("pool","guid")=""                                   ; INTERNAL: only on devOps session: contains the pool guid
	set %mindParams("execStatus")=0                                     ; INTERNAL: true if currently executing command
	set %mindParams("rundownRequested")=0                               ; INTERNAL: true if rundown is request
	set %mindParams("ctrl-c")="ALL-PROCESSES"                           ; determine the action when CTRL-C is pressed. Can be: "SERVER-ONLY" or "ALL-PROCESSES"
	set %mindParams("logExecFailureAsError")=1                          ; if set, will log exec failures at same log level as errors
	;
	set %mindCRLF=$zchar(13,10),LF=$zchar(10)
	set %mindParams("zroutines")=$zroutines
    ;
	use $principal:width=%mindParams("consoleWidth")
	;
	; if command line switch is --help or --version, process it right away...
    do:$get(params)'="" parse^%mindCmdLineParser(params,1)
    ;
	write %mindTrm("light_magenta"),"Initialization started...",!
    ;
	write %mindTrm("green")
	;
	; -------------------------------
	; parse config file
	; -------------------------------
	do parse^%mindConfigFileParser
	;
	; -------------------------------
	; parse params, if any (so, command line params will overwrite defaults AND config file settings)
	; -------------------------------
	do:$get(params)'="" parse^%mindCmdLineParser(params)
	;
	use $principal:width=%mindParams("consoleWidth")
	;
	; -------------------------------
	; process tls installation
	; -------------------------------
	set tlsStatus("libs")=$zsearch("$ydb_dist/plugin/libgtmcrypt.so",-1)'=""
	set tlsStatus("config")=$zsearch("$ydb_dist/plugin/etc/mind/mind.ydbcrypt",-1)'=""
	if tlsStatus("libs"),tlsStatus("config") set %mindParams("tlsInstalled")=1
	;
    if %mindParams("useTls"),%mindParams("tlsInstalled")=0 do  write %mindTrm("tty_reset"),!! zhalt 32
    . write !,%mindTrm("red")
    . if tlsStatus("libs")=0,tlsStatus("config")=0 write "tls NOT installed" quit
    . write "tls configuration file not found"
    ;
	; -------------------------------
	; parse users file
	; -------------------------------
	if $$getUsers^%mindUsersParser=0  write ! zhalt 1
    ;
	; -------------------------------
	; parse userApi file
	; -------------------------------
	if $$parse^%mindUserApiParser() do  zhalt 1
	. ;reset terminal
    . write %mindTrm("tty_reset"),!!
    ;
	; -------------------------------
	; detect SIGUSR2 and set flag
	; -------------------------------
	set $zinterrupt="set:$zyintrsig=""SIGUSR2"" %mindParams(""sigusr2"")=1"
    if $ZSIGPROC($job,"USR2")
    ;
	; -------------------------------
	; store current settings
	; -------------------------------
	do storeSettings^%mindNSsession
	;
	; -------------------------------
    ; setup the log device
	; -------------------------------
    set %mindParams("logDevice")=$select(%mindParams("logFile")="":$principal,1:%mindParams("logFile"))
    ;
   	write !!,%mindTrm("light_magenta"),"Initialization completed ok"
    ;
	; -------------------------------
    ; display uAPI result
	; -------------------------------
    if $order(%mindParams("uApi",""))'="" do dumpShort^%mindUserApiViewer:%mindParams("uApiShowFull")=0,dumpFull^%mindUserApiViewer:%mindParams("uApiShowFull")=1
    else  write !
    ;
	; -------------------------------
	; display splash screen
	; -------------------------------
	write %mindTrm("bgnd_black"),!
	write %mindTrm("yellow"),"MIND:   ",?37,%mindTrm("light_cyan"),%mindVersion,!
	write %mindTrm("yellow"),"Copyright:",?37,%mindTrm("light_cyan"),"(C) DnaSoft B.V. 2025-2027",!
	write %mindTrm("yellow"),"YottaDB:   ",?37,%mindTrm("light_cyan"),$zpiece($ZYRELEASE," ",2),!
	write %mindTrm("yellow"),"OS:   ",?37,%mindTrm("light_cyan"),$zpiece($ZYRELEASE," ",3),!
	write %mindTrm("yellow"),"Platform:   ",?37,%mindTrm("light_cyan"),$zpiece($ZYRELEASE," ",4),!
	;
	;write !!,%mindTrm("white")_"Using the following parameters:",!
	write %mindTrm("yellow")_"PID:",?37,%mindTrm("cyan")_$job,!
	write %mindTrm("yellow")_"Transport protocol:",?37,%mindTrm("cyan")_%mindParams("protocol"),!
	if %mindParams("protocol")="TCP" write %mindTrm("yellow")_"Listen port:",?37,%mindTrm("cyan")_%mindParams("port"),!
	else  write %mindTrm("yellow")_"UDS file:",?37,%mindTrm("cyan")_%mindParams("udsBasePath")_%mindParams("udsFile"),!
	write %mindTrm("yellow")_"Max sockets:",?37,%mindTrm("cyan")_$VIEW("MAX_SOCKETS"),!

	write %mindTrm("yellow")_"Socket nagle algorithm:",?37,%mindTrm("cyan")_$select(%mindParams("socketNagle"):"Yes",1:"No"),!
	write %mindTrm("yellow")_"Socket pool interval:",?37,%mindTrm("cyan")_%mindParams("socketPoolInterval")_" ms.",!
	write %mindTrm("yellow")_"Socket YDB rbuffer size:",?37,%mindTrm("cyan")_%mindParams("socketZbfsize")_" bytes",!
	write %mindTrm("yellow")_"Socket Kernel rbuffer size:",?37,%mindTrm("cyan")_%mindParams("socketZibfsize")_" bytes",!
	write %mindTrm("yellow")_"Stringify M record length::",?37,%mindTrm("cyan")_%mindParams("stringifyMRecordLength")_" bytes",!


	write %mindTrm("yellow")_"Session idle timeout:",?37,%mindTrm("cyan")_$select(%mindParams("idleTimeout")=0:"unlimited",1:%mindParams("idleTimeout")_" mins"),!
	write %mindTrm("yellow")_"Char set:",?37,%mindTrm("cyan")_$zchset,!
	write %mindTrm("yellow")_"Use TLS:",?37,%mindTrm("cyan")_$select(%mindParams("useTls"):"Yes",1:$select(%mindParams("tlsInstalled"):"No",1:"Not installed or configured")),!
	write %mindTrm("yellow")_"Log level:",?37,%mindTrm("cyan")_$$convertLevelNumber^%mindLogger(%mindParams("logLevel")),!
	write %mindTrm("yellow")_"Log to:",?37,%mindTrm("cyan")_$select(%mindParams("logFile")="":"CONSOLE",1:%mindParams("logFile")),!
	write %mindTrm("yellow")_"Log exec failure as error:",?37,%mindTrm("cyan")_$select(%mindParams("logExecFailureAsError"):"Yes",1:"No"),!
	if %mindParams("logFile")="" write %mindTrm("yellow")_"Console width:",?37,%mindTrm("cyan")_%mindParams("consoleWidth"),!
	write %mindTrm("yellow")_"Dump requests:",?37,%mindTrm("cyan")_$select(%mindParams("dumpRequest"):"Yes",1:"No"),!
	write %mindTrm("yellow")_"Dump responses:",?37,%mindTrm("cyan")_$select(%mindParams("dumpResponse"):"Yes",1:"No"),!
	write %mindTrm("yellow")_"Statistics:",?37,%mindTrm("cyan")_$select(%mindParams("stats")=1:"Only grand totals",%mindParams("stats")=2:"Detailed",1:"Off"),!
	write %mindTrm("yellow")_"Errors dump:",?37,%mindTrm("cyan")_$select(%mindParams("errorDump")=0:"None",%mindParams("errorDump")=1:"Brief",1:"Extended"),!
	write:%mindParams("initOnly") %mindTrm("yellow")_"Init only:",?37,%mindParams("initOnly"),!
	write %mindTrm("yellow")_"User API dir:",?37,%mindTrm("cyan")_%mindParams("userApiDir"),!
	write %mindTrm("yellow")_"SIGUSR2 handler:",?37,%mindTrm("cyan")_$select(%mindParams("sigusr2"):"Yes",1:"No"),!
	write %mindTrm("yellow")_"CTRL-C handler:",?37,%mindTrm("cyan")_%mindParams("ctrl-c"),!
	;
	; reset terminal
	write %mindTrm("tty_reset"),!
	;
	; ----------------------------------
	; initiaize socket server
	; ----------------------------------
	goto:%mindParams("initOnly")=0 start^%mindSocketServer
	;
	halt
