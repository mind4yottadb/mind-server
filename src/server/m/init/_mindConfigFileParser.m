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
; This routine process the configuration file
;
parse
	new level,string,buffer,counter,ix,line,parLeft,parRight,configFile
	new found
	;
	set level=$zlevel
	;
	; look for config file
	set configFile="$ydb_dist/plugin/etc/mind/mind.conf"
	set configFile=$zsearch(configFile,-1)
	if configFile="" write !,%mindTrm("red"),"Configuration file: "_configFile_" not found..." quit
	open configFile:(read:EXCEPTION="goto configFileError")
	use configFile
	;
	for  quit:$zeof  read string set buffer($increment(counter))=$ztranslate(string,$zchar(13),"")
	;
closeFile
	close configFile
	;
	write !,"Processing conf file: "_configFile
	set ix=0 for  set ix=$order(buffer(ix)) quit:ix=""  do
	. set line=$ztranslate(buffer(ix),$char(9),"")
	. quit:$translate(line," ","")=""
	. quit:$zextract(line,1,1)="#"
	. ;
	. set parLeft=$zconvert($piece(line,"=",1),"L")
	. set parRight=$ztranslate($piece(line,"=",2)," ","")
	. ; ******************************
	. ; port=value
	. ; ******************************
	. if parLeft="port" do  quit
	. . if parRight="" write !,%mindTrm("red"),"  Warning on line ",ix,": No port number specified..." quit
	. . if (parRight<%mindParams("min"))!(parRight>%mindParams("max")) write !,%mindTrm("red"),"  Warning on line ",ix,": Port number not valid..." quit
	. . set %mindParams("port")=parRight
	. ;
	. ; ******************************
	. ; --log-level value
	. ; ******************************
	. if parLeft="log-level" do  quit
	. . set found=0
	. . if parRight="" write !,%mindTrm("red"),"  Warning on line ",ix,": No log level specified..." quit
	. . set parRight=$zconvert(parRight,"L")
	. . set:$find(%mindParams("logLevels"),","_parRight_",") found=1
	. . if found=0 write !,%mindTrm("red"),"  Warning on line ",ix,": Invalid log level specified..." quit
	. . set %mindParams("logLevel")=$$convertLevel^%mindLogger(parRight)
	. ;
	. ; ******************************
	. ; --logFile value
	. ; ******************************
	. if parLeft="log-file" do  quit
	. . if parRight="" write !,%mindTrm("red"),"  Warning on line ",ix,": No path specified..." quit
	. . if $$openFile^%mindLogger(parRight)=0 write !!,%mindTrm("red"),"WARNING: Log file could not be opened, defaulting to console.",!! quit
	. . else  set %mindParams("logFile")=parRight
	. ;
	. ; ******************************
	. ; userApiDir=/path/to/dir
	. ; ******************************
	. if parLeft="uapi-dir" do  quit
	. . if parRight="" write !,%mindTrm("red"),"  Warning on line ",ix,": No path specified..." quit
	. . if $zsearch(parRight,-1)="" write !,%mindTrm("red"),"  Warning on line ",ix,": Path not found..." quit
	. . if $$isDir^%mindUtils(parRight)=0 write !,%mindTrm("red"),"  Warning on line ",ix,": Path is not a directory..." quit
	. . set %mindParams("userApiDir")=parRight
	. ;
	. ; ******************************
	. ; dump-request=YES || NO
	. ; ******************************
	. if parLeft="dump-request" do  quit
	. . set parRight=$zconvert(parRight,"U")
	. . if parRight'="YES",parRight'="NO" write !,%mindTrm("red"),"  Warning on line ",ix,": Only YES and NO supported..." quit
	. . set %mindParams("dumpRequest")=$select(parRight="YES":1,1:0)
	. ;
	. ; ******************************
	. ; dump-response=YES || NO
	. ; ******************************
	. if parLeft="dump-response" do  quit
	. . set parRight=$zconvert(parRight,"U")
	. . if parRight'="YES",parRight'="NO" write !,%mindTrm("red"),"  Warning on line ",ix,": Only YES and NO supported..." quit
	. . set %mindParams("dumpResponse")=$select(parRight="YES":1,1:0)
	. ;
	. ; ******************************
	. ; use-tls=YES || NO
	. ; ******************************
	. if parLeft="use-tls" do  quit
	. . set parRight=$zconvert(parRight,"U")
	. . if parRight'="YES",parRight'="NO" write !,%mindTrm("red"),"  Warning on line ",ix,": Only YES and NO supported..." quit
	. . set %mindParams("useTls")=$select(parRight="YES":1,1:0)
	. ;
	. ; ******************************
	. ; statistics=OFF | GRAND | DETAILS
	. ; ******************************
	. if parLeft="statistics" do  quit
	. . set parRight=$zconvert(parRight,"U")
	. . if parRight'="OFF",parRight'="GRAND",parRight'="DETAILS" write !,%mindTrm("red"),"  Warning on line ",ix,": Only OFF, GRAND and DETAILS supported..." quit
	. . set %mindParams("stats")=$select(parRight="OFF":0,parRight="GRAND":1,1:2)
	. ;
	. ; ******************************
	. ; error-dump=NONE | BRIEF | EXTENDED
	. ; ******************************
	. if parLeft="error-dump" do  quit
	. . set parRight=$zconvert(parRight,"U")
	. . if parRight'="NONE",parRight'="BRIEF",parRight'="EXTENDED" write !,%mindTrm("red"),"  Warning on line ",ix,": Only NONE, BRIEF and EXTENDED supported..." quit
	. . set %mindParams("errorDump")=$select(parRight="NONE":0,parRight="BRIEF":1,1:2)
	. ;
	. ; ******************************
	. ; protocol=value
	. ; ******************************
	. if parLeft="protocol" do  quit
	. . if parRight="" write !,%mindTrm("red"),"  Warning on line ",ix,": requires TCP or UDS..." quit
	. . set parRight=$zconvert(parRight,"U")
	. . if parRight'="TCP",parRight'="UDS" write !,%mindTrm("red"),"  Warning on line ",ix,": Only TCP and UDS supported..." quit
	. . set %mindParams("protocol")=parRight
	. ;
	. ; ******************************
	. ; uds-file=filename
	. ; ******************************
	. if parLeft="uds-file" do  quit
	. . if parRight="" write !,%mindTrm("red"),"  Warning on line ",ix,": must provide a filename..." quit
	. . if $zlength(parRight)<3 write !,%mindTrm("red"),"  Warning on line ",ix,": Filename must be longer than 2 character..." quit
	. . set %mindParams("udsFile")=parRight
	. ;
	. ; ******************************
	. ; console-width=value
	. ; ******************************
	. if parLeft="console-width" do  quit
	. . if parRight=""!(parRight<32)!(parRight>1024) write !,%mindTrm("red"),"  Warning on line ",ix,": console-width must be between 32 and 1024..." quit
	. . set %mindParams("consoleWidth")=parRight
	. ;
	. ; ******************************
	. ; session-idle-timeout=value
	. ; ******************************
	. if parLeft="session-idle-timeout" do  quit
	. . if parRight=""!(parRight<0)!(parRight>2000) write !,%mindTrm("red"),"  Warning on line ",ix,": session-idle-timeout must be between 0 and 2000..." quit
	. . set %mindParams("idleTimeout")=parRight
	. ;
	. ; ******************************
	. ; ctrl-c
	. ; ******************************
	. if parLeft="ctrl-c" do  quit
	. . if parRight="" write !,%mindTrm("red"),"  Warning on line ",ix,": ctrl-c requires server-only or all-processes..." quit
	. . set parRight=$zconvert(parRight,"U")
	. . if parRight'="SERVER-ONLY",parRight'="ALL-PROCESSES" write !,%mindTrm("red"),"  Warning on line ",ix,": ctrl-c: only server-only or all-processes supported..." quit
	. . set %mindParams("ctrl-c")=parRight
	. ;
	. ; ******************************
	. ; log-exec-failure-as-error=YES|NO
	. ; ******************************
	. if parLeft="log-exec-failure-as-error" do  quit
	. . if parRight="" write !,%mindTrm("red"),"  Warning on line ",ix,": log-exec-failure-as-error requires yes or no..." quit
	. . set parRight=$zconvert(parRight,"U")
	. . if parRight'="YES",parRight'="NO" write !,%mindTrm("red"),"  Warning on line ",ix,": log-exec-failure-as-error: only yes and no supported..." quit
	. . set %mindParams("logExecFailureAsError")=$select(parRight="YES":1,1:0)
	. ;
	. ; ******************************
	. ; socket-nagle=YES|NO
	. ; ******************************
	. if parLeft="socket-nagle" do  quit
	. . if parRight="" write !,%mindTrm("red"),"  Warning on line ",ix,": socket-nagle requires yes or no..." quit
	. . set parRight=$zconvert(parRight,"U")
	. . if parRight'="YES",parRight'="NO" write !,%mindTrm("red"),"  Warning on line ",ix,": socket-nagle: only yes and no supported..." quit
	. . set %mindParams("socketNagle")=$select(parRight="YES":1,1:0)
	. ;
	. ; ******************************
	. ; socket-pool-interval=value
	. ; ******************************
	. if parLeft="socket-pool-interval" do  quit
	. . if parRight=""!(parRight<1)!(parRight>900) write !,%mindTrm("red"),"  Warning on line ",ix,": socket-pool-interval must be between 1 and 900..." quit
	. . set %mindParams("socketPoolInterval")=parRight
	. ;
	. ; ******************************
	. ; socket-zbfsize=value
	. ; ******************************
	. if parLeft="socket-zbfsize" do  quit
	. . if parRight=""!(parRight<1024)!(parRight>1048576) write !,%mindTrm("red"),"  Warning on line ",ix,": socket-zbfsize must be between 1024 and 1048576..." quit
	. . set %mindParams("socketZbfsize")=parRight
	. ;
	. ; ******************************
	. ; socket-zibfsize=value
	. ; ******************************
	. if parLeft="socket-zibfsize" do  quit
	. . if parRight=""!(parRight<1024)!(parRight>1048576) write !,%mindTrm("red"),"  Warning on line ",ix,": socket-zibfsize must be between 1024 and 1048576..." quit
	. . set %mindParams("socketZibfsize")=parRight
	. ;
	. ; ******************************
	. ; stringify-m-record-length=value
	. ; ******************************
	. if parLeft="stringify-m-record-length" do  quit
	. . if parRight=""!(parRight<256)!(parRight>1048576) write !,%mindTrm("red"),"  Warning on line ",ix,": stringify-m-record-length must be between 256 and 1048576..." quit
	. . set %mindParams("stringifyMRecordLength")=parRight
	. ;
	. ; INVALID ENTRY
	. ; ******************************
	. write !,%mindTrm("red"),"  Warning on line ",ix,": Invalid switch..."
	;
	write %mindTrm("green"),!,"conf file processed..."
	;
continueAfterConfigFileError
	quit
	;
	;
configFileError
	new errorNumber
	;
	set errorNumber=$zpiece($zstatus,",",1)
	zgoto:errorNumber=150373082 level:closeFile
	use zpout
	write !,%mindTrm("red"),"WARNING: Error opening configuration file...",!
	write "Filename: ",configFile,!,$zstatus ;"Error:",$zpiece($zstatus,",",6),%mindTrm("white"),!
	zgoto level:continueAfterConfigFileError
	;
