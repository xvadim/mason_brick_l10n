import 'dart:io';
import 'package:mason/mason.dart';

void run(HookContext context) async {
    final directory = Directory.current.path;

    _generateArbFiles(context, directory);
    await _addDependencies(context, directory);

    print('✓ Done!');
}

Future<void> _addDependencies(HookContext context, String directory) async {
    context.logger.info('Adding dependencies...');

    await Future.wait([
        _runFlutterCommand(['pub','add','intl:any'], directory),
        _runFlutterCommand(['pub', 'add', 
            'flutter_localizations', 
            '--sdk=flutter'], directory),
    ]);

    await _runFlutterCommand(['pub', 'get'], directory);
}

Future<void> _runFlutterCommand(List<String> args, String directory) =>
    Process.run('flutter', args, runInShell: true, workingDirectory: directory);

void _generateArbFiles(HookContext context, String directory) {
    final localesDirectory = directory + '/lib/l10n';
    final locales = context.vars['locales'];
    for(final loc in locales) {
        _generateArbFile(context, localesDirectory, loc);
    }
}

void _generateArbFile(HookContext context, String directory, String locale) {
    context.logger.info("Creating a file for '$locale' locale...");
    final contents = '{\n  "@@locale": "$locale"\n}\n';
    final file = File('$directory/app_$locale.arb');
    file.writeAsStringSync(contents, flush: true);
}
