# Rode na RAIZ do projeto (onde fica o pubspec.yaml), depois de copiar o .gitignore e a pasta test deste pacote.
# Remove do Git os arquivos que nao deveriam estar la (continuam no seu computador, exceto os antigos de lib).

git rm --cached -r android/build 2>$null
git rm --cached android/local.properties 2>$null
git rm --cached flutter_application_1.iml android/flutter_application_1_android.iml 2>$null

# arquivos antigos que sobraram
git rm -f lib/servicos/supabaseCliente.dart 2>$null
git rm -f lib/tela_acessibilidade.dart lib/tela_home.dart lib/tela_inicial.dart lib/tela_login.dart lib/tela_perfil.dart 2>$null
git rm -f test/widget_test.dart 2>$null

git add .gitignore test/formatos_test.dart
git status
