class Flashcard {
  const Flashcard(this.question, this.answer);

  final String question;
  final String answer;
}

class Deck {
  const Deck({
    required this.id,
    required this.title,
    required this.isPremium,
    required this.cards,
  });

  final String id;
  final String title;
  final bool isPremium;
  final List<Flashcard> cards;

  String cardId(int index) => '$id:$index';

  int knownCount(Set<String> known) => [
        for (var i = 0; i < cards.length; i++)
          if (known.contains(cardId(i))) i,
      ].length;
}

const List<Deck> decks = [
  Deck(
    id: 'flutter',
    title: 'Flutter',
    isPremium: false,
    cards: [
      Flashcard(
        'What is the difference between StatelessWidget and StatefulWidget?',
        'A StatefulWidget has a State object that survives rebuilds and can call setState.',
      ),
      Flashcard(
        'What does the const keyword give a widget?',
        'A compile-time constant instance, which Flutter can skip rebuilding.',
      ),
      Flashcard(
        'What are keys used for?',
        'To preserve state when widgets of the same type move within a list.',
      ),
      Flashcard(
        'ref.watch vs ref.read in Riverpod?',
        'watch rebuilds on change. read gets the value once, for callbacks.',
      ),
      Flashcard(
        'What does mounted tell you?',
        'Whether the State is still in the tree. Check it after an await.',
      ),
      Flashcard(
        'Future vs Stream?',
        'A Future completes once. A Stream can emit many values.',
      ),
    ],
  ),
  Deck(
    id: 'git',
    title: 'Git',
    isPremium: false,
    cards: [
      Flashcard(
        'merge vs rebase?',
        'Merge keeps both histories with a merge commit. Rebase replays commits on a new base.',
      ),
      Flashcard(
        'What does git stash do?',
        'Saves uncommitted changes aside and cleans the working tree.',
      ),
      Flashcard(
        'reset vs revert?',
        'reset moves the branch pointer. revert adds a commit that undoes another.',
      ),
      Flashcard(
        'What does cherry-pick do?',
        'Applies the changes of one commit onto the current branch.',
      ),
      Flashcard(
        'fetch vs pull?',
        'fetch downloads only. pull also merges or rebases.',
      ),
      Flashcard(
        'What is a detached HEAD?',
        'HEAD points to a commit instead of a branch.',
      ),
    ],
  ),
  Deck(
    id: 'java',
    title: 'Java',
    isPremium: true,
    cards: [
      Flashcard(
        '== vs equals()?',
        '== compares references for objects. equals compares by the class definition of equality.',
      ),
      Flashcard(
        'Checked vs unchecked exceptions?',
        'Checked ones must be declared or caught. Unchecked ones extend RuntimeException.',
      ),
      Flashcard(
        'What is a record?',
        'A concise class for immutable data with generated accessors, equals and hashCode.',
      ),
      Flashcard(
        'What does volatile guarantee?',
        'Visibility of writes across threads, but not atomicity of compound actions.',
      ),
      Flashcard(
        'ArrayList vs LinkedList?',
        'ArrayList has fast index access. LinkedList has cheap inserts at a known node.',
      ),
      Flashcard(
        'What are virtual threads?',
        'Lightweight threads scheduled by the JVM, suited to blocking I/O.',
      ),
    ],
  ),
  Deck(
    id: 'angular',
    title: 'Angular',
    isPremium: true,
    cards: [
      Flashcard(
        'What is a signal?',
        'A reactive value that notifies its consumers when it changes.',
      ),
      Flashcard(
        'What is a standalone component?',
        'A component that declares its own imports without an NgModule.',
      ),
      Flashcard(
        'What is dependency injection used for?',
        'Providing services to classes without them constructing those services.',
      ),
      Flashcard(
        'What does OnPush change detection do?',
        'Checks the component only on specific triggers such as new input references or events.',
      ),
      Flashcard(
        'What does the async pipe do?',
        'Subscribes in the template and unsubscribes automatically.',
      ),
      Flashcard(
        'What is lazy loading?',
        'Loading route code only when the route is first visited.',
      ),
    ],
  ),
];
