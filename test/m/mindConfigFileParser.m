;#################################################################
;#                                                               #
;# Copyright (c) 2025-2026 DnaSoft B.V. and/or its subsidiaries. #
;# All rights reserved.                                          #
;#                                                               #
;#   This source code contains the intellectual property         #
;#   of its copyright holder(s), and is made available           #
;#   under a license.  If you do not know the terms of           #
;#   the license, please stop and do not read further.           #
;#                                                               #
;#################################################################
;
mindConfigFileParser
	; Requires M-Unit
	;
test if $text(^%ut)="" quit
	do en^%ut($text(+0),3)
	;
	write !
	;
	quit
	;
STARTUP
	do backupConfigFile^%mindTestUtils
	write !,"Backup created..."
	;
	quit
	;
	;
SHUTDOWN
	do restoreConfigFile^%mindTestUtils
	write !!,"Backup restored..."
	;
	quit
	;
	;
COMM0	;@test
    quit
COMM1	;@test -----------------  comments and empty lines
	quit
COMM2	;@test
	quit
COMM3 	;@test comments and empty lines
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="# comment"_LF_"   "_LF_"#extra comment with no space"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
COMM4 	;@test line with tabs
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="# comment"_LF_"   "_$char(9)_LF_"#extra comment"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
PORT0	;@test
    quit
PORT1	;@test -----------------  port       -
	quit
PORT2	;@test
	quit
PORT3 	;@test port only
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="port"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: No port number specified",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
PORT4 	;@test port with string
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="port test"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
PORT5 	;@test port with value outside range 80-49151
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="port 1023"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
PORT6 	;@test port with value outside range 80-49151
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="port 49152"
    do writeToConfig^%mindTestUtils(.string)

    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
PORT7 	;@test port with valid value but with space separator
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="port 49152"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
PORT8 	;@test port with valid value inside range 80-49151
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="port=1024"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
PORT9 	;@test port with valid value inside range 80-49151
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="port=49151"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
PORT10 	;@test port with valid value inside range 80-49151
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="port=49151"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Processing users configuration file",.ret)
    do eq^%ut(found,1,"string not found")
    set found=$$findStringInArray^%mindTestUtils("Listen port:",.ret)
    do eq^%ut(found,1,"header not set")
    set found=$$findStringInArray^%mindTestUtils("49151",.ret)
    do eq^%ut(found,1,"value not set")
    ;
	quit
	;
	;
LOGLEVEL0	;@test
    quit
LOGLEVEL1	;@test -----------------  log-level       -
	quit
LOGLEVEL2	;@test
	quit
LOGLEVEL3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log level"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
LOGLEVEL4 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-level"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: No log level specified",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
LOGLEVEL5 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-level everything"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
LOGLEVEL6 	;@test good syntax, good param, extra param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-level=none yes"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid log level specified",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
LOGLEVEL7 	;@test good syntax, none
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-level=none"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
LOGLEVEL8 	;@test good syntax, sessions
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-level=sessions"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
LOGLEVEL9 	;@test good syntax, commands
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-level=commands"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
LOGLEVEL10 	;@test good syntax, responses
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-level=timings"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
LOGLEVEL11 	;@test good syntax, responses
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-level=timings"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Processing users configuration file",.ret)
    do eq^%ut(found,1,"string not found")
    set found=$$findStringInArray^%mindTestUtils("Log level:",.ret)
    do eq^%ut(found,1,"header not set")
    set found=$$findStringInArray^%mindTestUtils("timings",.ret)
    do eq^%ut(found,1,"value not set")
    ;
	quit
	;
	;
LOGFILE0	;@test
    quit
LOGFILE1	;@test -----------------  log-file       -
	quit
LOGFILE2	;@test
	quit
LOGFILE3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log file"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
LOGFILE4 	;@test good syntax, no params
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-file"
    do writeToConfig^%mindTestUtils(.string)

    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: No path specified",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
LOGFILE5 	;@test good syntax, no params
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-file="
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: No path specified",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
LOGFILE6 	;@test good syntax, file not exist
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-file=/opt/trr/test"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Log file could not be opened, defaulting to console",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
LOGFILE7 	;@test good syntax, file good
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-file=/tmp/mind.log"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
LOGFILE8 	;@test good syntax, file good
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-file=/tmp/mind.log"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Processing users configuration file",.ret)
    do eq^%ut(found,1,"string not found")
    set found=$$findStringInArray^%mindTestUtils("Log to:",.ret)
    do eq^%ut(found,1,"header not set")
    set found=$$findStringInArray^%mindTestUtils("/tmp/mind.log",.ret)
    do eq^%ut(found,1,"value not set")
    ;
	quit
	;
	;
USRCMDDIR0	;@test
    quit
USRCMDDIR1	;@test -----------------  uapi-dir       -
	quit
USRCMDDIR2	;@test
	quit
USRCMDDIR3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="user commands dir"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
USRCMDDIR4 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="userApiDir"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
USRCMDDIR5 	;@test good syntax, no path
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uapi-dir"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: No path specified",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
USRCMDDIR6 	;@test good syntax, invalid path
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uapi-dir=sfgkdkdjdkfljsd"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Path not found",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
USRCMDDIR7 	;@test good syntax, file
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uapi-dir=$ydb_dist/plugin/etc/mind/users.json"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Path is not a directory",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
USRCMDDIR8 	;@test good syntax, valid path
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uapi-dir=$ydb_dist/plugin/etc/mind"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("conf file processed",.ret)
    ;
    do eq^%ut(foundIx>0,1,"should have no dump inbetween")
    ;
	quit
	;
	;
USRCMDDIR9 	;@test good syntax, file, no equal separator
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uapi-dir $ydb_dist/plugin/etc/mind/mind.conf"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
USRCMDDIR10 	;@test good syntax, valid path
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uapi-dir=$ydb_dist/plugin/etc/mind/"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("File: users has errors...",.ret)
    do eq^%ut(found,1,"string not found")
    ;
	quit
	;
	;
USRCMDDIR11 	;@test good syntax, path with file instead of dir
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uapi-dir=$ydb_dist/plugin/etc/mind/users.json"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Path is not a directory",.ret)
    do eq^%ut(found,1,"string not found")
    ;
	quit
	;
	;
DUMPREQ0	;@test
    quit
DUMPREQ1	;@test -----------------  dump-request       -
	quit
DUMPREQ2	;@test
	quit
DUMPREQ3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump request"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
DUMPREQ4 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dumpRequest"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
DUMPREQ5 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump-request"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only YES and NO supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
DUMPREQ6 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump-request="
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only YES and NO supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
DUMPREQ7 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump-request=maybe"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only YES and NO supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
DUMPREQ8 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump-request=yes"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
DUMPREQ9 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump-request=no"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
DUMPREQ10 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump-request=Yes"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
DUMPREQ11 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump-request=Yes"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Processing users configuration file",.ret)
    do eq^%ut(found,1,"string not found")
    set found=$$findStringInArray^%mindTestUtils("Dump requests:",.ret)
    do eq^%ut(found,1,"header not set")
    set found=$$findStringInArray^%mindTestUtils("6mYes",.ret)
    do eq^%ut(found,1,"value not set")
    ;
	quit
	;
	;
DUMPRES0	;@test
    quit
DUMPRES1	;@test -----------------  dump-response       -
	quit
DUMPRES2	;@test
	quit
DUMPRES3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump response"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
DUMPRES4 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dumpResponse"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
DUMPRES5 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump-response"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only YES and NO supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
DUMPRES6 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump-response="
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only YES and NO supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
DUMPRES7 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump-response=maybe"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only YES and NO supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
DUMPRES8 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump-response=yes"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
DUMPRES9 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump-response=no"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
DUMPRES10 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump-response=Yes"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
DUMPRES11 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="dump-response=Yes"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Processing users configuration file",.ret)
    do eq^%ut(found,1,"string not found")
    ;
	quit
	;
	;
STATS0	;@test
    quit
STATS1	;@test -----------------  statistics       -
	quit
STATS2	;@test
	quit
STATS3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="statistic"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
STATS4 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="statistics"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only OFF, GRAND and DETAILS supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
STATS5 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="statistics="
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only OFF, GRAND and DETAILS supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
STATS6 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="statistics=maybe"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only OFF, GRAND and DETAILS supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
STATS7 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="statistics=off"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
STATS8 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="statistics=grand"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
STATS9 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="statistics=details"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
STATS10 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="statistics=details"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Processing users configuration file",.ret)
    do eq^%ut(found,1,"string not found")
    set found=$$findStringInArray^%mindTestUtils("Statistics:",.ret)
    do eq^%ut(found,1,"header not set")
    set found=$$findStringInArray^%mindTestUtils("6mDetailed",.ret)
    do eq^%ut(found,1,"value not set")
    ;
	quit
	;
	;
ERRDUMP0	;@test
    quit
ERRDUMP1	;@test -----------------  error-dump       -
	quit
ERRDUMP2	;@test
	quit
ERRDUMP3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="error"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
ERRDUMP4 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="errorDump"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
ERRDUMP5 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="error-dump"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only NONE, BRIEF and EXTENDED supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
ERRDUMP6 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="error-dump="
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only NONE, BRIEF and EXTENDED supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
ERRDUMP7 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="error-dump=onlysome"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only NONE, BRIEF and EXTENDED supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
ERRDUMP8 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="error-dump=none"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
ERRDUMP9 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="error-dump=brief"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
ERRDUMP10 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="error-dump=extended"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
ERRDUMP11 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="error-dump=EXTENDED"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
ERRDUMP12 	;@test good syntax, good param,verify value
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="error-dump=EXTENDED"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Processing users configuration file",.ret)
    do eq^%ut(found,1,"string not found")
    set found=$$findStringInArray^%mindTestUtils("Errors dump:",.ret)
    do eq^%ut(found,1,"header not set")
    set found=$$findStringInArray^%mindTestUtils("6mExtended",.ret)
    do eq^%ut(found,1,"value not set")
    ;
	quit
	;
	;
USETLS0	;@test
    quit
USETLS1	;@test -----------------  use-tls       -
	quit
USETLS2	;@test
	quit
USETLS3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="use tls"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
USETLS4 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="useTls"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
USETLS5 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="use-tls"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only YES and NO supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
USETLS6 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="use-tls="
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only YES and NO supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
USETLS7 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="use-tls=maybe"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only YES and NO supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
USETLS8 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="use-tls=yes"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
USETLS9 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="use-tls=no"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
USETLS10 	;@test good syntax, good param
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="use-tls=Yes"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("Processing conf file",.ret)
    ;
    do eq^%ut(ret(foundIx+1),"conf file processed...","should have no dump inbetween")
    ;
	quit
	;
	;
USETLS11 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="use-tls=Yes"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Processing users configuration file",.ret)
    do eq^%ut(found,1,"string not found")
    ;
	quit
	;
	;
PROT0	;@test
    quit
PROT1	;@test -----------------  protocol       -
	quit
PROT2	;@test
	quit
PROT3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="protocol uds"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
PROT4 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="protocol"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: requires TCP or UDS",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
PROT5 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="protocol=udp"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Only TCP and UDS supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
PROT6 	;@test good syntax, good param, lower case
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="protocol=tcp"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("[38;5;6mTCP",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
PROT7 	;@test good syntax, good param, upper case
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="protocol=TCP"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("[38;5;6mTCP",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
PROT8 	;@test good syntax, good param, lower case
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="protocol=uds"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("[38;5;6mUDS",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
PROT9 	;@test good syntax, good param, upper case
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="protocol=UDS"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("[38;5;6mUDS",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
UDSFILE0	;@test
    quit
UDSFILE1	;@test -----------------  uds-file       -
	quit
UDSFILE2	;@test
	quit
UDSFILE3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uds file"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
UDSFILE4 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uds-fi"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
UDSFILE5 	;@test good syntax, no path
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uds-file="
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils(" line 1: must provide a filename",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
UDSFILE6 	;@test too short
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uds-file=s"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Filename must be longer than 2 character",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
UDSFILE8 	;@test good syntax, valid path
    new string,LF,ret,foundIx
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uds-file=$ydb_dist/plugin/etc/mind"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set foundIx=$$findIndexInArray^%mindTestUtils("conf file processed",.ret)
    ;
    do eq^%ut(foundIx>0,1,"should have no dump inbetween")
    ;
	quit
	;
	;
UDSFILE9 	;@test good syntax, file, no equal separator
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uds-file $ydb_dist/plugin/etc/mind/mind.conf"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
UDSFILE10 	;@test good syntax, valid path
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uapi-dir=$ydb_dist/plugin/etc/mind/"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("File: users has errors...",.ret)
    do eq^%ut(found,1,"string not found")
    ;
	quit
	;
	;
UDSFILE11 	;@test good syntax, path with file instead of dir
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="uapi-dir=$ydb_dist/plugin/etc/mind/users.json"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Path is not a directory",.ret)
    do eq^%ut(found,1,"string not found")
    ;
	quit
	;
	;
CONWIDTH0	;@test
    quit
CONWIDTH1	;@test -----------------  console-width       -
	quit
CONWIDTH2	;@test
	quit
CONWIDTH3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="console-w"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
CONWIDTH4 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="console-width"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("console-width must be between 32 and 1024",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
CONWIDTH5 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="console-width=true"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("console-width must be between 32 and 1024",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
CONWIDTH6 	;@test good syntax, invalid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="console-width=31"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("console-width must be between 32 and 1024",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
CONWIDTH7 	;@test good syntax, invalid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="console-width=1025"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("console-width must be between 32 and 1024",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
CONWIDTH8 	;@test good syntax, valid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="console-width=32"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("console-width must be between 32 and 1024",.ret)
    ;
    do eq^%ut(found,0,"error not found")
    ;
	quit
	;
	;
CONWIDTH9 	;@test good syntax, valid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="console-width=1024"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("console-width must be between 32 and 1024",.ret)
    ;
    do eq^%ut(found,0,"error not found")
    ;
	quit
	;
	;
IDLETIMEOUT0	;@test
    quit
IDLETIMEOUT1	;@test -----------------  session-idle-timeout       -
	quit
IDLETIMEOUT2	;@test
	quit
IDLETIMEOUT3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="session-idle-timeou"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
IDLETIMEOUT4 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="session-idle-timeout"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("session-idle-timeout must be between 0 and 2000",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
IDLETIMEOUT5 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="session-idle-timeout=true"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("session-idle-timeout must be between 0 and 2000",.ret)
    ;
    do eq^%ut(found,0,"error not found")
    ;
	quit
	;
	;
IDLETIMEOUT6 	;@test good syntax, invalid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="session-idle-timeout=-1"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("session-idle-timeout must be between 0 and 2000",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
IDLETIMEOUT7 	;@test good syntax, invalid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="session-idle-timeout=2001"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("session-idle-timeout must be between 0 and 2000",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
IDLETIMEOUT8 	;@test good syntax, valid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="session-idle-timeout=0"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("session-idle-timeout must be between 0 and 2000",.ret)
    ;
    do eq^%ut(found,0,"error not found")
    ;
	quit
	;
	;
IDLETIMEOUT9 	;@test good syntax, valid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="session-idle-timeout=2000"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("session-idle-timeout must be between 0 and 2000",.ret)
    ;
    do eq^%ut(found,0,"error not found")
    ;
	quit
	;
	;
CTRLC0	;@test
    quit
CTRLC1	;@test -----------------  ctrl-c       -
	quit
CTRLC2	;@test
	quit
CTRLC3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="ctrlc"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
CTRLC4 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="ctrlc="
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
CTRLC5 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="ctrl-c="
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: ctrl-c requires server-only or all-processes",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
CTRLC6 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="ctrl-c=test"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: ctrl-c: only server-only or all-processes supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
CTRLC7 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="ctrl-c=all-processes"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("[38;5;6mALL-PROCESSES",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
CTRLC8 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="ctrl-c=server-only"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("[38;5;6mSERVER-ONLY",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
CTRLC9 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="ctrl-c=ALL-processes"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("[38;5;6mALL-PROCESSES",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
CTRLC10 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="ctrl-c=server-ONLY"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("[38;5;6mSERVER-ONLY",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
EXECERR0	;@test
    quit
EXECERR1	;@test -----------------  log-exec-failure-as-error       -
	quit
EXECERR2	;@test
	quit
EXECERR3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-exec-failure-"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
EXECERR4 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-exec-failure-="
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
EXECERR5 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-exec-failure-as-error="
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: log-exec-failure-as-error requires yes or no",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
EXECERR6 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-exec-failure-as-error=test"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: log-exec-failure-as-error: only yes and no supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
EXECERR7 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-exec-failure-as-error=YES"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Log exec failure as error:  "_$C(27)_"[38;5;6mYes",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
EXECERR8 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-exec-failure-as-error=YeS"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Log exec failure as error:  "_$C(27)_"[38;5;6mYes",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
EXECERR9 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-exec-failure-as-error=nO"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Log exec failure as error:  "_$C(27)_"[38;5;6mNo",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
EXECERR10 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="log-exec-failure-as-error=No"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Log exec failure as error:  "_$C(27)_"[38;5;6mNo",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKNAGLE0	;@test
    quit
SOCKNAGLE1	;@test -----------------  socket-nagle       -
	quit
SOCKNAGLE2	;@test
	quit
SOCKNAGLE3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-nagl-"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKNAGLE4 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-nagl="
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKNAGLE5 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-nagle="
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: socket-nagle requires yes or no",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKNAGLE6 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-nagle=test"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: socket-nagle: only yes and no supported",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKNAGLE7 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-nagle=YES"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Socket nagle algorithm:     "_$C(27)_"[38;5;6mYes",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKNAGLE8 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-nagle=YeS"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Socket nagle algorithm:     "_$C(27)_"[38;5;6mYes",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKNAGLE9 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-nagle=nO"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Socket nagle algorithm:     "_$C(27)_"[38;5;6mNo",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKNAGLE10 	;@test good syntax, good param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-nagle=No"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Socket nagle algorithm:     "_$C(27)_"[38;5;6mNo",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKZBFSIZE0	;@test
    quit
SOCKZBFSIZE1	;@test -----------------  socket-zbfsize       -
	quit
SOCKZBFSIZE2	;@test
	quit
SOCKZBFSIZE3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-zbfsiz"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKZBFSIZE4 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-zbfsize"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-zbfsize must be between 1024 and 1048576",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKZBFSIZE5 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-zbfsize=true"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-zbfsize must be between 1024 and 1048576",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKZBFSIZE6 	;@test good syntax, invalid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-zbfsize=-1"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-zbfsize must be between 1024 and 1048576",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKZBFSIZE7 	;@test good syntax, invalid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-zbfsize=1023"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-zbfsize must be between 1024 and 1048576",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKZBFSIZE8 	;@test good syntax, valid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-1048576=0"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-zbfsize must be between 1024 and 1048576",.ret)
    ;
    do eq^%ut(found,0,"error not found")
    ;
	quit
	;
	;
SOCKZBFSIZE9 	;@test good syntax, valid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-1048576=1048577"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-zbfsize must be between 1024 and 1048576",.ret)
    ;
    do eq^%ut(found,0,"error not found")
    ;
	quit
	;
	;
SOCKZIBFSIZE0	;@test
    quit
SOCKZIBFSIZE1	;@test -----------------  socket-zibfsize       -
	quit
SOCKZIBFSIZE2	;@test
	quit
SOCKZBIFSIZE3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-zibfsiz"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKZIBFSIZE4 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-zibfsize"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-zibfsize must be between 1024 and 1048576",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKZIBFSIZE5 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-zibfsize=true"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-zibfsize must be between 1024 and 1048576",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKZIBFSIZE6 	;@test good syntax, invalid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-zibfsize=-1"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-zibfsize must be between 1024 and 1048576",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKZIBFSIZE7 	;@test good syntax, invalid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-zibfsize=1023"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-zibfsize must be between 1024 and 1048576",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKZIBFSIZE8 	;@test good syntax, valid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-1048576=0"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-zibfsize must be between 1024 and 1048576",.ret)
    ;
    do eq^%ut(found,0,"error not found")
    ;
	quit
	;
	;
SOCKZIBFSIZE9 	;@test good syntax, valid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-1048576=1024"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-zibfsize must be between 1024 and 1048576",.ret)
    ;
    do eq^%ut(found,0,"error not found")
    ;
	quit
	;
	;
SOCKPOOLINT0	;@test
    quit
SOCKPOOLINT1	;@test -----------------  socket-pool-interval       -
	quit
SOCKPOOLINT2	;@test
	quit
SOCKPOOLINT3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-pool-interva"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKPOOLINT4 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-pool-interval"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-pool-interval must be between 1 and 900",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKPOOLINT5 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-pool-interval=true"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-pool-interval must be between 1 and 900",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKPOOLINT6 	;@test good syntax, invalid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-pool-interval=-0"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-pool-interval must be between 1 and 900",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKPOOLINT7 	;@test good syntax, invalid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-pool-interval=901"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-pool-interval must be between 1 and 900",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
SOCKPOOLINT8 	;@test good syntax, valid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-pool-interval=1"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-pool-interval must be between 1 and 900",.ret)
    ;
    do eq^%ut(found,0,"error not found")
    ;
	quit
	;
	;
SOCKPOOLINT9 	;@test good syntax, valid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="socket-pool-interval=900"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("socket-pool-interval must be between 1 and 900",.ret)
    ;
    do eq^%ut(found,0,"error not found")
    ;
	quit
	;
	;
JSONMRECLENGTH0	;@test
    quit
JSONMRECLENGTH1	;@test -------  stringify-m-record-length    -
	quit
JSONMRECLENGTH2	;@test
	quit
JSONMRECLENGTH3 	;@test bad syntax
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="stringify-m-record-lengt"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("Warning on line 1: Invalid switch",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
JSONMRECLENGTH4 	;@test good syntax, no param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="stringify-m-record-length"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("stringify-m-record-length must be between 256 and 1048576",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
JSONMRECLENGTH5 	;@test good syntax, bad param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="stringify-m-record-length=true"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("stringify-m-record-length must be between 256 and 1048576",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
JSONMRECLENGTH6 	;@test good syntax, invalid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="stringify-m-record-length=255"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("stringify-m-record-length must be between 256 and 1048576",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
JSONMRECLENGTH7 	;@test good syntax, invalid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="stringify-m-record-length=1048577"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("stringify-m-record-length must be between 256 and 1048576",.ret)
    ;
    do eq^%ut(found,1,"error not found")
    ;
	quit
	;
	;
JSONMRECLENGTH8 	;@test good syntax, valid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="stringify-m-record-length=1048576"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("stringify-m-record-length must be between 256 and 1048576",.ret)
    ;
    do eq^%ut(found,0,"error not found")
    ;
	quit
	;
	;
JSONMRECLENGTH9 	;@test good syntax, valid param
    new string,LF,ret,found
    ;
    set LF=$zchar(10)
    ;
    ; create a new one
    set string="stringify-m-record-length=256"
    do writeToConfig^%mindTestUtils(.string)
    ;
    set *ret=$$runMind^%mindTestUtils()
    set found=$$findStringInArray^%mindTestUtils("stringify-m-record-length must be between 256 and 1048576",.ret)
    ;
    do eq^%ut(found,0,"error not found")
    ;
	quit
	;
	;

