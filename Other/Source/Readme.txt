The base application's source code is available from the portable app's homepage, listed in the help.html file (if applicable).

Additional information about the application and its features is also available on the homepage.

LICENSE
=======

This package's installer and launcher are released under the GPL.

The launcher is the PortableApps.com Launcher, which is available with its full source code and documentation at:
https://portableapps.com/development

Developers using the PortableApps.com Launcher are requested to leave this directory intact and unchanged.

USER CONFIGURATION
==================

Some of the PortableApps.com Launcher settings can be customized by the user through an INI file named TerminalPortable.ini, placed next to TerminalPortable.exe.

If you are happy with the default settings, no additional configuration is required. An example INI file is included with this package to help you get started.

To use it, copy AppNamePortable.ini from this directory, rename it to TerminalPortable.ini, and place it next to TerminalPortable.exe.

The available options are:

   [TerminalPortable]
   CustomPATH=
   AdditionalParameters=
   DisableSplashScreen=false
   RunLocally=false
   Java=auto
   Java64=auto

The AdditionalParameters entry allows you to pass additional command-line parameters to the application when launching it.

The DisableSplashScreen entry allows you to run the launcher without displaying the splash screen. The default value is false.

The RunLocally entry allows you to run the portable application from read-only media. This feature is known as Live Mode.

When enabled, the launcher copies the required application files to a temporary directory on the host computer, runs the application from there, and deletes the temporary files after the application closes.

This can be useful when running the application from a CD or when using a computer that may be compromised by spyware or viruses, allowing you to keep your portable device write-protected.

Please note that any changes made during a Live Mode session will not be saved back to your portable device.

The default value is false.

The CustomPATH entry allows you to specify additional directories to be added to the application's PATH environment variable.

Multiple directories can be specified by separating them with semicolons (;).

For example:

   CustomPATH=\PortableApps\CommonFiles\Node64;\PortableApps\CommonFiles\Python

Important: Custom paths can be specified without using a drive letter. All paths are resolved relative to the root of the drive containing TerminalPortable.exe.

The Java entry allows you to configure Java runtime detection for 32-bit launchers.

The Java64 entry allows you to configure Java runtime detection for 64-bit launchers.

Both entries support the following values:

   auto    Automatically detect Java in the CommonFiles directory.
   false   Disable automatic Java detection for the corresponding architecture.
   Folder  Specify a custom Java folder name inside the CommonFiles directory.

For example:

   Java=auto
   Java64=auto

This enables automatic Java detection for both architectures.

To disable Java detection for 32-bit launchers while keeping automatic detection enabled for 64-bit launchers:

   Java=false
   Java64=auto

To use custom Java folders:

   Java=Java
   Java64=OpenJDK64

Custom folder names are resolved relative to the CommonFiles directory on the drive containing TerminalPortable.exe.

The launcher checks the appropriate Java folder for the Java executable and sets the JAVA_HOME environment variable when a valid Java installation is found.