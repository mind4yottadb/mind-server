;#################################################################
;#                                                               #
;# Copyright (c) 2026 DnaSoft B.V. and/or its subsidiaries.      #
;# All rights reserved.                                          #
;#                                                               #
;#   This source code contains the intellectual property         #
;#   of its copyright holder(s), and is made available           #
;#   under a license.  If you do not know the terms of           #
;#   the license, please stop and do not read further.           #
;#                                                               #
;#################################################################
;
;
; ************************************************************
; register
; ************************************************************
; parameters:
;
; Returns:
; <RESP3 SIMPLE STRING> {GUID}
;
; ************************************************************
register
    if $get(%mindArgs(1))="" set %mindRes="-"_$$noJson^%mindErrors()_"No JSON provided"_%mindCRLF quit
    ;
    new JSONerr,buffer,ix,guid
    ;
    do parse^%mindJSON("%mindArgs(1)",$name(buffer),"JSONerr")
    if $data(JSONerr) set %mindRes="-"_$$jsonParseError^%mindErrors()_"Error parsing JSON: "_$get(JSONerr(1))_" "_$get(JSONerr(2))_%mindCRLF quit
    ;
    set ix="" for  set ix=$order(buffer(ix)) quit:ix=""  set %mindParams("pool","pids",buffer(ix))=""
    ;
    ; generates a GUID if needed
    if %mindParams("pool","guid")="" do
    . set guid=$zyhash($zut,$zut),guid="f"_$zextract(guid,3,$zlength(guid)-1)
    . set guid=$zextract(guid,1,8)_"-"_$zextract(guid,9,12)_"-"_$zextract(guid,13,16)_"-"_$zextract(guid,17,20)_"-"_$zextract(guid,21,50)
    . ;
    . ; register it on the %mindParams
    . set %mindParams("pool","guid")=guid
    ;
    ; register it on the global for deferred calls
    kill ^%mindSessions("pools",%mindParams("pool","guid"),"pids")
    merge ^%mindSessions("pools",%mindParams("pool","guid"),"pids")=%mindParams("pool","pids")
    ;
    set %mindRes="+"_%mindParams("pool","guid")_%mindCRLF
    ;
    quit
    ;
    ;
; ************************************************************
; addProcessToPool
; ************************************************************
; parameters:
; 1 pool GUID
; 2 PID
;
; Returns:
; <RESP3 SIMPLE STRING> {path}
;
; ************************************************************
addProcessToPool
    if $get(%mindArgs(1))="" set %mindRes="-"_$$paramMissing^%mindErrors()_"No pool GUID provided"_%mindCRLF quit
    if $data(^%mindSessions("pools",%mindArgs(1)))=0 set %mindRes="-"_$$paramBadValue^%mindErrors()_"The provided GUID does not belong to a pool"_%mindCRLF quit
    if +$get(%mindArgs(2))=0 set %mindRes="-"_$$paramBadValue^%mindErrors()_"PID missing or not valid"_%mindCRLF quit
    ;
    set %mindParams("pool","pids",%mindArgs(2))=""
    set ^%mindSessions("pools",%mindArgs(1),"pids",%mindArgs(2))=""
    ;
    set %mindRes="+ok"_%mindCRLF
    ;
    quit
    ;
    ;
; ************************************************************
; removeProcessFromPool
; ************************************************************
; parameters:
; 1 pool GUID
; 2 PID
;
; Returns:
; <RESP3 SIMPLE STRING> {path}
;
; ************************************************************
removeProcessFromPool
    if $get(%mindArgs(1))="" set %mindRes="-"_$$paramMissing^%mindErrors()_"No pool GUID provided"_%mindCRLF quit
    if $data(^%mindSessions("pools",%mindArgs(1)))=0 set %mindRes="-"_$$paramBadValue^%mindErrors()_"The provided GUID does not belong to a pool"_%mindCRLF quit
    if +$get(%mindArgs(2))=0 set %mindRes="-"_$$paramBadValue^%mindErrors()_"PID missing or not valid"_%mindCRLF quit
    if $data(^%mindSessions("pools",%mindArgs(1),"pids",%mindArgs(2)))=0 set %mindRes="-"_$$paramBadValue^%mindErrors()_"The provided pid does not belong to the pool"_%mindCRLF quit
    ;
    kill %mindParams("pool","pids",%mindArgs(2))
    kill ^%mindSessions("pools",%mindArgs(1),"pids",%mindArgs(2))
    ;
    set %mindRes="+ok"_%mindCRLF
    ;
    quit
    ;
    ;
; ************************************************************
; getPoolStats
; ************************************************************
; parameters:
;
; Returns:
; <RESP3 SIMPLE STRING> {path}
;
; ************************************************************
getPoolStats
    if $data(%mindParams("pool","pids"))<10 set %mindRes="-"_$$poolNotRegistered^%mindErrors()_"The pool has not been registered or this process in not a devOps process"_%mindCRLF quit
    ;
    new pid,buffer,JDOM,JSONerr,ix
    new fileBuffer,procFile
    ;
    set pid="" for  set pid=$order(%mindParams("pool","pids",pid)) quit:pid=""  do
    . ; check if process is alive, otherwise mark it as K (killed) and proceed
    . if $zgetjpi(pid,"ISPROCALIVE")=0 set buffer(pid,"state")="K",buffer(pid,"pid")=pid quit
    . ; get /proc/ files
    . set procFile="/proc/"_pid_"/stat"
    . open procFile:(readonly:exception="set buffer(pid,""state"")=""K"",buffer(pid,""pid"")=pid quit ")
    . use procFile
    . read fileBuffer
    . close procFile
    . ;
    . set buffer(pid,"pid")=pid
    . set buffer(pid,"state")=$zpiece(fileBuffer," ",3)
    . set buffer(pid,"cpu","utime")=$zpiece(fileBuffer," ",14)
    . set buffer(pid,"cpu","stime")=$zpiece(fileBuffer," ",15)
    . ;
    . kill fileBuffer
    . set procFile="/proc/"_pid_"/status"
    . if $zsearch(procFile,-1)="" set buffer(pid,"state")="K",buffer(pid,"pid")=pid quit
    . ;
    . open procFile:readonly
    . use procFile
    . for row=1:1 quit:$zeof  read fileBuffer(row)
    . close procFile
    . ;
    . set buffer(pid,"memory","VmPeak")=$zpiece($$FUNC^%TRIM($zextract(fileBuffer(18),10,20))," ")
    . set buffer(pid,"memory","VmSize")=$zpiece($$FUNC^%TRIM($zextract(fileBuffer(19),10,20))," ")
    . set buffer(pid,"memory","VmLck")=$zpiece($$FUNC^%TRIM($zextract(fileBuffer(20),10,20))," ")
    . set buffer(pid,"memory","VmRss")=$zpiece($$FUNC^%TRIM($zextract(fileBuffer(23),10,20))," ")
    . set buffer(pid,"memory","VmHWM")=$zpiece($$FUNC^%TRIM($zextract(fileBuffer(22),10,20))," ")
    . ;
    . ; append timestamp
    . set buffer(pid,"timestamp")=$zut
    . ; append stats
    . merge buffer(pid,"stats")=^%mindSessions("stats",$job)
    ;
    ;
    ; create json
    do stringify^%mindJSON("buffer","JDOM","JSONerr")
    if $data(JSONerr) set %mindRes="-Error serializing JSON: "_$get(JSONerr(1))_" "_$get(JSONerr(2))_%mindCRLF quit
    ;
    set ix="" for  set ix=$order(JDOM(ix)) quit:ix=""  set %mindRes=%mindRes_JDOM(ix)
    ;
    set %mindRes=$$buildBlob^%mindRESP3(%mindRes)
    ;
    quit
    ;
    ;
; ************************************************************
; changeServerSetting
; ************************************************************
; parameters:
; 1 param name
; 2 param value
;
; Returns:
; <RESP3 SIMPLE STRING> ok
;
; ************************************************************
changeServerSetting
    if $get(%mindArgs(1))="" set %mindRes="-"_$$paramMissing^%mindErrors()_"No param name provided"_%mindCRLF quit
    if $$isNumber^%mindUtils(%mindArgs(2))=0 set %mindRes="-"_$$paramMissing^%mindErrors()_"No param value provided"_%mindCRLF quit
    if %mindParams("pool","guid")="" set %mindRes="-"_$$poolNotRegistered^%mindErrors()_"pool not registered"_%mindCRLF quit
    if %mindParams("sigusr2")=0 set %mindRes="-"_$$siguser2NotSupported^%mindErrors()_"SIGUSR2 is not supported"_%mindCRLF quit
    ;
    new pid,ret
    ;
    ; create command nodes
    set ^%mindSessions("pools",%mindParams("pool","guid"),"command","name")=%mindArgs(1)
    set ^%mindSessions("pools",%mindParams("pool","guid"),"command","value")=%mindArgs(2)
    ;
    if %mindArgs(1)="RESET_SERVER_STATS" do  goto changeServerSettingQuit
    . set pid="" for  set pid=$order(%mindParams("pool","pids",pid)) quit:pid=""  kill ^%mindSessions("stats",pid) do log^%mindLogger("Executed RESET_SERVER_STATS for PID: "_pid)
    ;
    ; send signal SIGUSR2 to all pids
    set pid="" for  set pid=$order(%mindParams("pool","pids",pid)) quit:pid=""  set ret=$zsigproc(pid,"SIGUSR2")   do log^%mindLogger("Sent SIGUSR2 to: "_pid_": "_ret)
    ;
changeServerSettingQuit
    set %mindRes="+ok"_%mindCRLF
    ;
    quit
    ;
    ;
; ************************************************************
; rundown
; ************************************************************
; parameters:
;
; Returns:
; <RESP3 SIMPLE STRING> ok
;
; ************************************************************
rundown
    ; send signal SIGUSR1 to all pids
    set pid="" for  set pid=$order(%mindParams("pool","pids",pid)) quit:pid=""  set ret=$zsigproc(pid,"SIGUSR1")   do log^%mindLogger("Sent SIGUSR1 to: "_pid_": "_ret)
    ;
    set %mindRes="+ok"_%mindCRLF
    ;
    quit
    ;
    ;
