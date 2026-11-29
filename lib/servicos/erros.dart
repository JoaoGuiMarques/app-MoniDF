//erro com mensagem pronta para mostrar ao usuario
class ErroApp implements Exception {
  final String message;
  const ErroApp(this.message);

  @override
  String toString() => message;
}
