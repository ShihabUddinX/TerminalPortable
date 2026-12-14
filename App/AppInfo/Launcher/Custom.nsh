${SegmentFile}
!include WinMessages.nsh
!include LogicLib.nsh
!addplugindir "\PortableApps\TerminalPortable\Other\Source\Plugins"

Var Lang
Var TerminalJava
Var TerminalJava64
Var strPath



${SegmentPrePrimary}
    ReadRegStr $0 HKLM "Software\Microsoft\Windows NT\CurrentVersion" "CurrentBuild"
    ${If} $0 < 19041
        MessageBox MB_OK|MB_ICONSTOP "Terminal Portable only runs on Windows 10 2004 (build 19041) or later!"
        Abort
    ${EndIf}

    ;=== Settings.json ===
    StrCpy $0 "$EXEDIR\Data\settings\settings.json"
    IfFileExists "$0" 0 json_update_done

    ;=== Load JSON ===
    ClearErrors
    JSON::Load "settings" "$0"
    IfErrors json_update_done

    ;=== Disable Environment Variable Reload ===
    ; Update profiles.defaults
    ClearErrors
    JSON::SetBool "settings" "profiles.defaults.$\"compatibility.reloadEnvironmentVariables$\"" false

    ;=== Update Existing Profile Entries ===
    ClearErrors
    JSON::Count "settings" "profiles.list"
    IfErrors json_save

    Pop $3
    StrCpy $4 0

json_profile_loop:
    IntCmp $4 $3 json_save json_profile_loop_start json_save

json_profile_loop_start:
    StrCpy $5 "profiles.list[$4].$\"compatibility.reloadEnvironmentVariables$\""

    ClearErrors
    JSON::Type "settings" "$5"
    IfErrors json_profile_next

    Pop $6

    ClearErrors
    JSON::SetBool "settings" "$5" false

json_profile_next:
    IntOp $4 $4 + 1
    Goto json_profile_loop

    ;=== Detect PortableApps.com Language ===
json_save:
    ReadEnvStr $1 PortableApps.comLocaleglibc
    ReadEnvStr $2 PAL:_IgnoreLanguage

    ${If} $1 != ""
    ${AndIf} $2 != "true"

        ;=== Default Language ===
        StrCpy $Lang "en-US"

        ;=== Language Mapping ===
        ${If} $1 == "de_DE"
            StrCpy $Lang "de-DE"
        ${ElseIf} $1 == "en_US"
            StrCpy $Lang "en-US"
        ${ElseIf} $1 == "es_ES"
            StrCpy $Lang "es-ES"
        ${ElseIf} $1 == "fr_FR"
            StrCpy $Lang "fr-FR"
        ${ElseIf} $1 == "it"
            StrCpy $Lang "it-IT"
        ${ElseIf} $1 == "ja"
            StrCpy $Lang "ja-JP"
        ${ElseIf} $1 == "ko"
            StrCpy $Lang "ko-KR"
        ${ElseIf} $1 == "pt"
        ${OrIf} $1 == "pt_BR"
            StrCpy $Lang "pt-BR"
        ${ElseIf} $1 == "ru"
            StrCpy $Lang "ru-RU"
        ${ElseIf} $1 == "sr"
            StrCpy $Lang "sr-Cyrl-RS"
        ${ElseIf} $1 == "uk"
            StrCpy $Lang "uk-UA"
        ${ElseIf} $1 == "zh_CN"
            StrCpy $Lang "zh-CN"
        ${EndIf}

        ;=== Set Language (Create or Replace) ===
        ClearErrors
        JSON::SetString "settings" "language" "$Lang"
        IfErrors json_update_done

    ${EndIf}

    ;=== Save JSON ===
    StrCpy $1 "$0.tmp"

    ClearErrors
    JSON::Save "settings" "$1"
    IfErrors json_update_done

    IfFileExists "$1" 0 json_update_done

    ;=== Replace Original File ===
    Delete "$0"
    Rename "$1" "$0"

json_update_done:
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

	ReadINIStr $TerminalJava "$EXEDIR\TerminalPortable.ini" "TerminalPortable" "Java"
	ReadINIStr $TerminalJava64 "$EXEDIR\TerminalPortable.ini" "TerminalPortable" "Java64"

	${GetParent} $EXEDIR $1

	StrCpy $strPath ""

	${If} $Bits = 64
		StrCpy $TerminalJava "$TerminalJava64"
	${EndIf}

	${If} $Bits = 64
		${If} $TerminalJava == "false"
			StrCpy $strPath ""
		${ElseIf} $TerminalJava == "auto"
			${If} ${FileExists} "$1\CommonFiles\Java64\bin\java.exe"
				StrCpy $strPath "$1\CommonFiles\Java64\bin"
			${ElseIf} ${FileExists} "$1\CommonFiles\JDK64\jre\bin\java.exe"
				StrCpy $strPath "$1\CommonFiles\JDK64\jre\bin"
			${ElseIf} ${FileExists} "$1\CommonFiles\OpenJDKJRE64\java.exe"
				StrCpy $strPath "$1\CommonFiles\OpenJDKJRE64\bin"
			${ElseIf} ${FileExists} "$1\CommonFiles\OpenJDK64\bin\java.exe"
				StrCpy $strPath "$1\CommonFiles\OpenJDK64\bin"
			${EndIf}
		${Else}
			${If} ${FileExists} "$1\CommonFiles\$TerminalJava\bin\java.exe"
				StrCpy $strPath "$1\CommonFiles\$TerminalJava\bin"
			${ElseIf} ${FileExists} "$1\CommonFiles\$TerminalJava\jre\bin\java.exe"
				StrCpy $strPath "$1\CommonFiles\$TerminalJava\jre\bin"
			${EndIf}
		${EndIf}
	${Else}
		${If} $TerminalJava == "false"
			StrCpy $strPath ""
		${ElseIf} $TerminalJava == "auto"
			${If} ${FileExists} "$1\CommonFiles\Java\bin\java.exe"
				StrCpy $strPath "$1\CommonFiles\Java\bin"
			${ElseIf} ${FileExists} "$1\CommonFiles\JDK\jre\bin\java.exe"
				StrCpy $strPath "$1\CommonFiles\JDK\jre\bin"
			${ElseIf} ${FileExists} "$1\CommonFiles\OpenJDKJRE\bin\java.exe"
				StrCpy $strPath "$1\CommonFiles\OpenJDKJRE\bin"
			${ElseIf} ${FileExists} "$1\CommonFiles\OpenJDK\bin\java.exe"
				StrCpy $strPath "$1\CommonFiles\OpenJDK\bin"
			${EndIf}
		${Else}
			${If} ${FileExists} "$1\CommonFiles\$TerminalJava\bin\java.exe"
				StrCpy $strPath "$1\CommonFiles\$TerminalJava\bin"
			${ElseIf} ${FileExists} "$1\CommonFiles\$TerminalJava\jre\bin\java.exe"
				StrCpy $strPath "$1\CommonFiles\$TerminalJava\jre\bin"
			${EndIf}
		${EndIf}
	${EndIf}

	${If} $strPath != ""
		${SetEnvironmentVariablesPath} JAVA_HOME "$strPath"
	${EndIf}
    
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