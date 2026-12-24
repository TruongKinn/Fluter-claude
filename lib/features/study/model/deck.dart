class Flashcard {
  const Flashcard(
    this.question,
    this.answer, {
    this.questionVi,
    this.answerVi,
    this.id,
  });

  final String question;
  final String answer;
  final String? questionVi;
  final String? answerVi;

  /// Set only for cards written by the user.
  final String? id;

  String questionFor(String language) =>
      language == 'vi' ? questionVi ?? question : question;

  String answerFor(String language) =>
      language == 'vi' ? answerVi ?? answer : answer;

  factory Flashcard.fromJson(Map<String, dynamic> json) => Flashcard(
        json['question'] as String,
        json['answer'] as String,
        id: json['id'] as String,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'question': question, 'answer': answer};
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

  String cardId(int index) => cards[index].id ?? '$id:$index';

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
        questionVi: 'StatelessWidget khác StatefulWidget thế nào?',
        answerVi: 'StatefulWidget có đối tượng State tồn tại qua các lần rebuild và gọi được setState.',
      ),
      Flashcard(
        'What does the const keyword give a widget?',
        'A compile-time constant instance, which Flutter can skip rebuilding.',
        questionVi: 'Từ khóa const mang lại gì cho widget?',
        answerVi: 'Một instance hằng lúc biên dịch, Flutter có thể bỏ qua khi rebuild.',
      ),
      Flashcard(
        'What are keys used for?',
        'To preserve state when widgets of the same type move within a list.',
        questionVi: 'Key dùng để làm gì?',
        answerVi: 'Giữ state khi các widget cùng kiểu đổi vị trí trong danh sách.',
      ),
      Flashcard(
        'ref.watch vs ref.read in Riverpod?',
        'watch rebuilds on change. read gets the value once, for callbacks.',
        questionVi: 'ref.watch khác ref.read thế nào trong Riverpod?',
        answerVi: 'watch rebuild khi giá trị đổi. read lấy giá trị một lần, dùng trong callback.',
      ),
      Flashcard(
        'What does mounted tell you?',
        'Whether the State is still in the tree. Check it after an await.',
        questionVi: 'mounted cho biết điều gì?',
        answerVi: 'State còn nằm trong cây widget hay không. Hãy kiểm tra sau await.',
      ),
      Flashcard(
        'Future vs Stream?',
        'A Future completes once. A Stream can emit many values.',
        questionVi: 'Future khác Stream thế nào?',
        answerVi: 'Future hoàn thành một lần. Stream có thể phát nhiều giá trị.',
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
        questionVi: 'merge khác rebase thế nào?',
        answerVi: 'Merge giữ cả hai lịch sử bằng merge commit. Rebase áp lại commit lên gốc mới.',
      ),
      Flashcard(
        'What does git stash do?',
        'Saves uncommitted changes aside and cleans the working tree.',
        questionVi: 'git stash làm gì?',
        answerVi: 'Cất tạm thay đổi chưa commit và làm sạch thư mục làm việc.',
      ),
      Flashcard(
        'reset vs revert?',
        'reset moves the branch pointer. revert adds a commit that undoes another.',
        questionVi: 'reset khác revert thế nào?',
        answerVi: 'reset dời con trỏ nhánh. revert thêm commit đảo ngược commit khác.',
      ),
      Flashcard(
        'What does cherry-pick do?',
        'Applies the changes of one commit onto the current branch.',
        questionVi: 'cherry-pick làm gì?',
        answerVi: 'Áp thay đổi của một commit vào nhánh hiện tại.',
      ),
      Flashcard(
        'fetch vs pull?',
        'fetch downloads only. pull also merges or rebases.',
        questionVi: 'fetch khác pull thế nào?',
        answerVi: 'fetch chỉ tải về. pull còn merge hoặc rebase.',
      ),
      Flashcard(
        'What is a detached HEAD?',
        'HEAD points to a commit instead of a branch.',
        questionVi: 'Detached HEAD là gì?',
        answerVi: 'HEAD trỏ vào một commit thay vì một nhánh.',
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
        questionVi: '== khác equals() thế nào?',
        answerVi: '== so sánh tham chiếu với đối tượng. equals so sánh theo định nghĩa bằng nhau của lớp.',
      ),
      Flashcard(
        'Checked vs unchecked exceptions?',
        'Checked ones must be declared or caught. Unchecked ones extend RuntimeException.',
        questionVi: 'Checked khác unchecked exception thế nào?',
        answerVi: 'Checked phải khai báo hoặc bắt. Unchecked kế thừa RuntimeException.',
      ),
      Flashcard(
        'What is a record?',
        'A concise class for immutable data with generated accessors, equals and hashCode.',
        questionVi: 'Record là gì?',
        answerVi: 'Lớp ngắn gọn cho dữ liệu bất biến, tự sinh accessor, equals và hashCode.',
      ),
      Flashcard(
        'What does volatile guarantee?',
        'Visibility of writes across threads, but not atomicity of compound actions.',
        questionVi: 'volatile đảm bảo điều gì?',
        answerVi: 'Các luồng thấy được giá trị ghi mới, nhưng thao tác ghép không nguyên tử.',
      ),
      Flashcard(
        'ArrayList vs LinkedList?',
        'ArrayList has fast index access. LinkedList has cheap inserts at a known node.',
        questionVi: 'ArrayList khác LinkedList thế nào?',
        answerVi: 'ArrayList truy cập theo chỉ số nhanh. LinkedList chèn rẻ tại node đã biết.',
      ),
      Flashcard(
        'What are virtual threads?',
        'Lightweight threads scheduled by the JVM, suited to blocking I/O.',
        questionVi: 'Virtual thread là gì?',
        answerVi: 'Luồng nhẹ do JVM lập lịch, hợp với I/O chặn.',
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
        questionVi: 'Signal là gì?',
        answerVi: 'Giá trị reactive báo cho nơi dùng khi nó thay đổi.',
      ),
      Flashcard(
        'What is a standalone component?',
        'A component that declares its own imports without an NgModule.',
        questionVi: 'Standalone component là gì?',
        answerVi: 'Component tự khai báo import, không cần NgModule.',
      ),
      Flashcard(
        'What is dependency injection used for?',
        'Providing services to classes without them constructing those services.',
        questionVi: 'Dependency injection dùng để làm gì?',
        answerVi: 'Cung cấp service cho lớp mà lớp không phải tự tạo.',
      ),
      Flashcard(
        'What does OnPush change detection do?',
        'Checks the component only on specific triggers such as new input references or events.',
        questionVi: 'OnPush change detection làm gì?',
        answerVi: 'Chỉ kiểm tra component khi có tín hiệu cụ thể như input đổi tham chiếu hoặc sự kiện.',
      ),
      Flashcard(
        'What does the async pipe do?',
        'Subscribes in the template and unsubscribes automatically.',
        questionVi: 'async pipe làm gì?',
        answerVi: 'Subscribe ngay trong template và tự unsubscribe.',
      ),
      Flashcard(
        'What is lazy loading?',
        'Loading route code only when the route is first visited.',
        questionVi: 'Lazy loading là gì?',
        answerVi: 'Chỉ tải code của route khi truy cập lần đầu.',
      ),
    ],
  ),
];
