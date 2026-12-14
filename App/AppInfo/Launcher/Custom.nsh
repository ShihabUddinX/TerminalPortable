${SegmentFile}
!include WinMessages.nsh
!include "StrFunc.nsh"
!include LogicLib.nsh
Var strPath

${StrRep}
${StrStr}

Var Lang

${SegmentPrePrimary}
    ReadRegStr $0 HKLM "Software\Microsoft\Windows NT\CurrentVersion" "CurrentBuild"
    ${If} $0 < 19041
        MessageBox MB_OK|MB_ICONSTOP "Terminal Portable only runs on Windows 10 2004 (build 19041) or later!"
        Abort
    ${EndIf}

    ; Select the settings.json path based on architecture.
    ; Change these paths if your package stores settings.json elsewhere.
    StrCpy $0 "$EXEDIR\Data\settings\settings.json"

    ; Continue normally if settings.json does not exist.
    IfFileExists "$0" 0 json_update_done

    StrCpy $1 "$0.tmp"

    ClearErrors
    FileOpen $2 "$0" r
    IfErrors json_update_done

    ClearErrors
    FileOpen $3 "$1" w
    IfErrors json_close_input

json_update_loop:
    ClearErrors
    FileRead $2 $4
    IfErrors json_update_finished

    ${StrRep} $4 $4 '"compatibility.reloadEnvironmentVariables": true' '"compatibility.reloadEnvironmentVariables": false'

    FileWrite $3 "$4"
    Goto json_update_loop

json_update_finished:
    FileClose $2
    FileClose $3

    ; Replace the original after writing the temporary file.
    IfFileExists "$1" 0 json_update_done
    Delete "$0"
    Rename "$1" "$0"
    Goto json_update_done

json_close_input:
    FileClose $2
    Delete "$1"

json_update_done:


;=== Detect PortableApps.com Language ===
ReadEnvStr $0 PortableApps.comLocaleglibc
ReadEnvStr $1 PAL:_IgnoreLanguage

${If} $0 != ""
${AndIf} $1 != "true"

    ;=== Default Language ===
    StrCpy $Lang "en-US"

    ;=== Language Mapping ===
    ${If} $0 == "de_DE"
        StrCpy $Lang "de-DE"
    ${ElseIf} $0 == "en_US"
        StrCpy $Lang "en-US"
    ${ElseIf} $0 == "es_ES"
        StrCpy $Lang "es-ES"
    ${ElseIf} $0 == "fr_FR"
        StrCpy $Lang "fr-FR"
    ${ElseIf} $0 == "it"
        StrCpy $Lang "it-IT"
    ${ElseIf} $0 == "ja"
        StrCpy $Lang "ja-JP"
    ${ElseIf} $0 == "ko"
        StrCpy $Lang "ko-KR"
    ${ElseIf} $0 == "pt"
    ${OrIf} $0 == "pt_BR"
        StrCpy $Lang "pt-BR"
    ${ElseIf} $0 == "ru"
        StrCpy $Lang "ru-RU"
    ${ElseIf} $0 == "sr"
        StrCpy $Lang "sr-Cyrl-RS"
    ${ElseIf} $0 == "uk"
        StrCpy $Lang "uk-UA"
    ${ElseIf} $0 == "zh_CN"
        StrCpy $Lang "zh-CN"
    ${EndIf}

    ;=== Update settings.json ===
    StrCpy $0 "$EXEDIR\Data\settings\settings.json"

    ${If} ${FileExists} "$0"

        StrCpy $1 "$0.tmp"

        ClearErrors
        FileOpen $2 "$0" r
        IfErrors language_update_done

        ClearErrors
        FileOpen $3 "$1" w
        IfErrors language_close_input

language_update_loop:
        ClearErrors
        FileRead $2 $4
        IfErrors language_update_finished

        ; Find the language property.
        ${StrStr} $5 $4 '"language": "'

        ${If} $5 != ""

            ; Find the end of the existing language value.
            ${StrStr} $6 $5 '",'

            ${If} $6 != ""

                ; Calculate the replacement positions.
                StrLen $7 $4
                StrLen $8 $5
                IntOp $7 $7 - $8

                StrLen $8 '"language": "'

                StrLen $9 $5
                StrLen $R0 $6
                IntOp $9 $9 - $R0
                IntOp $R0 $7 + $9

                ; Preserve the prefix and suffix.
                StrCpy $R1 $4 $7
                StrCpy $R2 $4 "" $R0

                ; Replace only the language value.
                StrCpy $4 '$R1"language": "$Lang$R2'

            ${EndIf}
        ${EndIf}

        FileWrite $3 "$4"
        Goto language_update_loop

language_update_finished:
        FileClose $2
        FileClose $3

        Delete "$0"
        Rename "$1" "$0"
        Goto language_update_done

language_close_input:
        FileClose $2
        Delete "$1"

language_update_done:

    ${EndIf}

${EndIf}
!macroend


${SegmentInit}
    ReadRegStr $0 HKLM "HARDWARE\DESCRIPTION\System" "Identifier"
    StrCpy $1 $0 3 0

    ${If} $1 == "ARM"
        ${ReadLauncherConfig} $ProgramExecutable Launch ProgramExecutableARM64
        ${SetEnvironmentVariablesPath} FullAppDir "$EXEDIR\App\TerminalARM64"
        Rename "$EXEDIR\App\Terminal\ProfileGeneratorIcons" "$EXEDIR\App\TerminalARM64\ProfileGeneratorIcons"
        Rename "$EXEDIR\App\Terminal64\ProfileGeneratorIcons" "$EXEDIR\App\TerminalARM64\ProfileGeneratorIcons"
        Rename "$EXEDIR\App\Terminal\ProfileIcons" "$EXEDIR\App\TerminalARM64\ProfileIcons"
        Rename "$EXEDIR\App\Terminal64\ProfileIcons" "$EXEDIR\App\TerminalARM64\ProfileIcons"
        Rename "$EXEDIR\App\Terminal\Images" "$EXEDIR\App\TerminalARM64\Images"
        Rename "$EXEDIR\App\Terminal64\Images" "$EXEDIR\App\TerminalARM64\Images"
        Rename "$EXEDIR\App\Terminal\Microsoft.UI.Xaml" "$EXEDIR\App\TerminalARM64\Microsoft.UI.Xaml"
        Rename "$EXEDIR\App\Terminal64\Microsoft.UI.Xaml" "$EXEDIR\App\TerminalARM64\Microsoft.UI.Xaml"
        FileOpen $0 "$EXEDIR\App\TerminalARM64\.portable" w
        FileWrite $0 ""
        FileClose $0
    ${Else}
        ${If} $Bits = 64
            ${SetEnvironmentVariablesPath} FullAppDir "$EXEDIR\App\Terminal64"
            Rename "$EXEDIR\App\Terminal\ProfileGeneratorIcons" "$EXEDIR\App\Terminal64\ProfileGeneratorIcons"
            Rename "$EXEDIR\App\TerminalARM64\ProfileGeneratorIcons" "$EXEDIR\App\Terminal64\ProfileGeneratorIcons"
            Rename "$EXEDIR\App\Terminal\ProfileIcons" "$EXEDIR\App\Terminal64\ProfileIcons"
            Rename "$EXEDIR\App\TerminalARM64\ProfileIcons" "$EXEDIR\App\Terminal64\ProfileIcons"
            Rename "$EXEDIR\App\Terminal\Images" "$EXEDIR\App\Terminal64\Images"
            Rename "$EXEDIR\App\TerminalARM64\Images" "$EXEDIR\App\Terminal64\Images"
            Rename "$EXEDIR\App\Terminal\Microsoft.UI.Xaml" "$EXEDIR\App\Terminal64\Microsoft.UI.Xaml"
            Rename "$EXEDIR\App\TerminalARM64\Microsoft.UI.Xaml" "$EXEDIR\App\Terminal64\Microsoft.UI.Xaml"
            FileOpen $0 "$EXEDIR\App\Terminal64\.portable" w
            FileWrite $0 ""
            FileClose $0
        ${Else}
            ${SetEnvironmentVariablesPath} FullAppDir "$EXEDIR\App\Terminal"
            Rename "$EXEDIR\App\Terminal64\ProfileGeneratorIcons" "$EXEDIR\App\Terminal\ProfileGeneratorIcons"
            Rename "$EXEDIR\App\TerminalARM64\ProfileGeneratorIcons" "$EXEDIR\App\Terminal\ProfileGeneratorIcons"
            Rename "$EXEDIR\App\Terminal64\ProfileIcons" "$EXEDIR\App\Terminal\ProfileIcons"
            Rename "$EXEDIR\App\TerminalARM64\ProfileIcons" "$EXEDIR\App\Terminal\ProfileIcons"
            Rename "$EXEDIR\App\Terminal64\Images" "$EXEDIR\App\Terminal\Images"
            Rename "$EXEDIR\App\TerminalARM64\Images" "$EXEDIR\App\Terminal\Images"
            Rename "$EXEDIR\App\Terminal64\Microsoft.UI.Xaml" "$EXEDIR\App\Terminal\Microsoft.UI.Xaml"
            Rename "$EXEDIR\App\TerminalARM64\Microsoft.UI.Xaml" "$EXEDIR\App\Terminal\Microsoft.UI.Xaml"
            FileOpen $0 "$EXEDIR\App\Terminal\.portable" w
            FileWrite $0 ""
            FileClose $0
        ${EndIf}
    ${EndIf}

    ${GetParent} $EXEDIR $1
	${GetParent} $EXEDIR $1
	
	${If} ${FileExists} "$1\CommonFiles\Java64\bin\java.exe"
	${AndIf} $Bits = 64
		StrCpy $strPath "$1\CommonFiles\Java64\bin"
	${ElseIf} ${FileExists} "$1\CommonFiles\JDK64\jre\bin\java.exe"
	${AndIf} $Bits = 64
		StrCpy $strPath "$1\CommonFiles\JDK64\jre\bin"
	${ElseIf} ${FileExists} "$1\CommonFiles\OpenJDKJRE64\java.exe"
	${AndIf} $Bits = 64
		StrCpy $strPath "$1\CommonFiles\OpenJDKJRE64\bin"
	${ElseIf} ${FileExists} "$1\CommonFiles\OpenJDK64\bin\java.exe"
	${AndIf} $Bits = 64
		StrCpy $strPath "$1\CommonFiles\OpenJDK64\bin"
	${ElseIf} ${FileExists} "$1\CommonFiles\Java\bin\java.exe"
		StrCpy $strPath "$1\CommonFiles\Java\bin"
	${ElseIf} ${FileExists} "$1\CommonFiles\JDK\jre\bin\java.exe"
		StrCpy $strPath "$1\CommonFiles\JDK\jre\bin"
	${ElseIf} ${FileExists} "$1\CommonFiles\OpenJDKJRE\bin\java.exe"
		StrCpy $strPath "$1\CommonFiles\OpenJDKJRE\bin"
	${ElseIf} ${FileExists} "$1\CommonFiles\OpenJDK\bin\java.exe"
		StrCpy $strPath "$1\CommonFiles\OpenJDK\bin"
	${EndIf}
    ${SetEnvironmentVariablesPath} JAVA_HOME "$strPath"
    
	ReadINIStr $0 "$EXEDIR\TerminalPortable.ini" "TerminalPortable" "CustomPATH"
	${If} $0 != ""
		${SetEnvironmentVariablesPath} "CustomPATH" "$0"
	${EndIf}
!macroend


${SegmentPostPrimary}
    FindFirst $0 $1 "$EXEDIR\Data\tools\*.exe"
    ${DoWhile} $1 != ""
        nsExec::Exec '"$SYSDIR\taskkill.exe" /F /IM "$1"'
        FindNext $0 $1
    ${Loop}
    FindClose $0
!macroend