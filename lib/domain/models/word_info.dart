enum WordTopic {
  meaning('المعنى'),
  grammar('الإعراب'),
  morphology('التصريف'),
  readings('القراءات');

  const WordTopic(this.label);

  final String label;
}

class WordInfo {
  const WordInfo({required this.word, required this.content});

  final String word;
  final String content;
}
