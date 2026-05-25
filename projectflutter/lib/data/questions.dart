import '../models/question.dart';

class QuestionBank {
  static const List<String> topics = [
    'Khái niệm và quy tắc giao thông',
    'Biển báo hiệu đường bộ',
    'Vạch kẻ đường và cọc tiêu',
    'Tốc độ và khoảng cách',
    'Văn hóa và đạo đức lái xe',
    'Kỹ thuật lái xe',
    'Sa hình',
  ];

  static final List<Question> allQuestions = [
    // --- Khái niệm và quy tắc giao thông ---
    const Question(
      id: 1,
      text:
          'Người điều khiển xe mô tô phải đội mũ bảo hiểm có cài quai đúng quy cách khi nào?',
      options: [
        'Chỉ khi đi trên đường cao tốc',
        'Khi tham gia giao thông trên tất cả các tuyến đường',
        'Chỉ khi đi ban đêm',
        'Khi chở theo người ngồi sau',
      ],
      correctIndex: 1,
      explanation:
          'Theo Luật Giao thông đường bộ, người điều khiển xe mô tô và người ngồi sau phải đội mũ bảo hiểm có cài quai đúng quy cách khi tham gia giao thông trên tất cả các tuyến đường.',
      isCritical: true,
      topic: 'Khái niệm và quy tắc giao thông',
    ),
    const Question(
      id: 2,
      text:
          'Nồng độ cồn tối đa cho phép trong máu đối với người điều khiển xe mô tô là bao nhiêu?',
      options: [
        '50 miligam/100 mililít máu',
        '80 miligam/100 mililít máu',
        '0 miligam/100 mililít máu',
        '40 miligam/100 mililít máu',
      ],
      correctIndex: 2,
      explanation:
          'Theo quy định hiện hành, người điều khiển xe mô tô không được có nồng độ cồn trong máu (0 miligam/100 mililít máu).',
      isCritical: true,
      topic: 'Khái niệm và quy tắc giao thông',
    ),
    const Question(
      id: 3,
      text:
          'Khi gặp đường giao nhau không có tín hiệu đèn và biển báo, người điều khiển phải nhường đường cho xe đến từ hướng nào?',
      options: [
        'Xe đến từ bên trái',
        'Xe đến từ bên phải',
        'Xe đi thẳng',
        'Xe có kích thước lớn hơn',
      ],
      correctIndex: 1,
      explanation:
          'Tại nơi đường giao nhau không có tín hiệu đèn và biển báo, người điều khiển phải nhường đường cho xe đến từ bên phải.',
      topic: 'Khái niệm và quy tắc giao thông',
    ),
    const Question(
      id: 4,
      text: 'Hành vi nào sau đây bị nghiêm cấm khi tham gia giao thông?',
      options: [
        'Bật đèn xi nhan khi chuyển hướng',
        'Sử dụng điện thoại cầm tay khi đang lái xe',
        'Giảm tốc độ khi vào đường vòng',
        'Dừng xe bên phải đường',
      ],
      correctIndex: 1,
      isCritical: true,
      topic: 'Khái niệm và quy tắc giao thông',
    ),
    const Question(
      id: 5,
      text: 'Xe mô tô được phép đi như thế nào trên đường có nhiều làn xe?',
      options: [
        'Đi bất kỳ làn nào tuỳ thích',
        'Chỉ đi trên làn đường ngoài cùng bên phải',
        'Đi trên làn xe bên trái',
        'Đi vào làn xe của ô tô nếu không có xe',
      ],
      correctIndex: 1,
      topic: 'Khái niệm và quy tắc giao thông',
    ),
    const Question(
      id: 6,
      text:
          'Khi muốn chuyển hướng, người lái xe phải bật xi nhan trước bao nhiêu mét?',
      options: [
        '10 mét',
        '20 mét',
        '30 mét',
        '50 mét',
      ],
      correctIndex: 2,
      topic: 'Khái niệm và quy tắc giao thông',
    ),
    const Question(
      id: 7,
      text: 'Người điều khiển xe mô tô có được chở hàng hoá không?',
      options: [
        'Không được phép chở hàng hoá',
        'Được chở hàng hoá nhưng không vượt quá quy định về kích thước và trọng lượng',
        'Chỉ được chở hàng nhẹ dưới 5kg',
        'Được chở hàng tuỳ ý',
      ],
      correctIndex: 1,
      topic: 'Khái niệm và quy tắc giao thông',
    ),

    // --- Biển báo hiệu đường bộ ---
    const Question(
      id: 8,
      text: 'Biển báo hình tròn nền đỏ có ý nghĩa gì?',
      options: [
        'Biển báo nguy hiểm',
        'Biển báo cấm',
        'Biển báo hiệu lệnh',
        'Biển báo chỉ dẫn',
      ],
      correctIndex: 1,
      explanation:
          'Biển báo hình tròn nền đỏ là biển báo cấm, nhằm báo các điều cấm hoặc hạn chế mà người tham gia giao thông phải tuân theo.',
      topic: 'Biển báo hiệu đường bộ',
    ),
    const Question(
      id: 9,
      text:
          'Biển báo hình tam giác nền vàng (hoặc trắng) viền đỏ có ý nghĩa gì?',
      options: [
        'Biển báo cấm',
        'Biển chỉ dẫn',
        'Biển báo nguy hiểm',
        'Biển hiệu lệnh',
      ],
      correctIndex: 2,
      topic: 'Biển báo hiệu đường bộ',
    ),
    const Question(
      id: 10,
      text: 'Biển "Cấm đi ngược chiều" có hình dạng như thế nào?',
      options: [
        'Hình tròn nền xanh, mũi tên trắng quay đầu',
        'Hình tròn nền đỏ, vạch ngang trắng',
        'Hình tam giác nền vàng',
        'Hình vuông nền xanh',
      ],
      correctIndex: 1,
      isCritical: true,
      topic: 'Biển báo hiệu đường bộ',
    ),
    const Question(
      id: 11,
      text: 'Biển báo "Đường ưu tiên" có hình dạng như thế nào?',
      options: [
        'Hình tròn nền vàng',
        'Hình thoi nền vàng viền trắng',
        'Hình vuông nền xanh',
        'Hình tam giác nền trắng',
      ],
      correctIndex: 1,
      topic: 'Biển báo hiệu đường bộ',
    ),
    const Question(
      id: 12,
      text: 'Gặp biển "Dừng lại" (STOP), người lái xe phải làm gì?',
      options: [
        'Giảm tốc độ và quan sát',
        'Dừng hẳn xe trước vạch dừng, quan sát và chỉ đi khi an toàn',
        'Đi chậm lại và nhường đường',
        'Chỉ dừng khi có xe khác đang đi',
      ],
      correctIndex: 1,
      isCritical: true,
      topic: 'Biển báo hiệu đường bộ',
    ),
    const Question(
      id: 13,
      text: 'Biển hình tròn nền xanh lam có ý nghĩa gì?',
      options: [
        'Biển báo cấm',
        'Biển báo nguy hiểm',
        'Biển hiệu lệnh (bắt buộc thực hiện)',
        'Biển chỉ dẫn',
      ],
      correctIndex: 2,
      topic: 'Biển báo hiệu đường bộ',
    ),

    // --- Vạch kẻ đường và cọc tiêu ---
    const Question(
      id: 14,
      text: 'Vạch liền đơn màu trắng giữa đường có ý nghĩa gì?',
      options: [
        'Được phép vượt qua để vượt xe',
        'Không được phép vượt qua',
        'Chỉ được vượt khi quan sát thấy an toàn',
        'Ranh giới giữa phần đường xe cơ giới và xe thô sơ',
      ],
      correctIndex: 1,
      topic: 'Vạch kẻ đường và cọc tiêu',
    ),
    const Question(
      id: 15,
      text: 'Vạch đứt đoạn giữa đường cho phép điều gì?',
      options: [
        'Không được phép vượt qua',
        'Được phép vượt qua khi an toàn',
        'Chỉ xe ưu tiên mới được vượt',
        'Chỉ vượt ban ngày',
      ],
      correctIndex: 1,
      topic: 'Vạch kẻ đường và cọc tiêu',
    ),
    const Question(
      id: 16,
      text: 'Vạch kẻ đường màu vàng liền có ý nghĩa gì?',
      options: [
        'Phân chia chiều xe chạy, không được vượt qua',
        'Làn đường ưu tiên cho xe buýt',
        'Đường dành cho người đi bộ',
        'Khu vực dừng đỗ xe',
      ],
      correctIndex: 0,
      topic: 'Vạch kẻ đường và cọc tiêu',
    ),

    // --- Tốc độ và khoảng cách ---
    const Question(
      id: 17,
      text:
          'Tốc độ tối đa cho phép của xe mô tô khi đi trong khu đô thị là bao nhiêu?',
      options: [
        '40 km/h',
        '50 km/h',
        '60 km/h',
        '80 km/h',
      ],
      correctIndex: 1,
      topic: 'Tốc độ và khoảng cách',
    ),
    const Question(
      id: 18,
      text:
          'Tốc độ tối đa cho phép của xe mô tô khi đi trên đường ngoài khu đô thị là bao nhiêu?',
      options: [
        '60 km/h',
        '70 km/h',
        '80 km/h',
        '90 km/h',
      ],
      correctIndex: 2,
      topic: 'Tốc độ và khoảng cách',
    ),
    const Question(
      id: 19,
      text: 'Khi trời mưa, đường trơn, tài xế cần xử lý thế nào về tốc độ?',
      options: [
        'Giữ nguyên tốc độ bình thường',
        'Tăng tốc để qua nhanh vùng trơn',
        'Giảm tốc độ phù hợp với điều kiện đường',
        'Chỉ giảm tốc khi thấy nguy hiểm',
      ],
      correctIndex: 2,
      topic: 'Tốc độ và khoảng cách',
    ),
    const Question(
      id: 20,
      text:
          'Khoảng cách an toàn tối thiểu khi đi sau xe khác ở tốc độ 60 km/h là bao nhiêu?',
      options: [
        '15 mét',
        '25 mét',
        '35 mét',
        '55 mét',
      ],
      correctIndex: 2,
      topic: 'Tốc độ và khoảng cách',
    ),
    const Question(
      id: 21,
      text: 'Trường hợp nào sau đây được phép vượt xe?',
      options: [
        'Vượt khi đường có vạch liền',
        'Vượt khi xe phía trước đang giảm tốc để nhường đường',
        'Vượt xe khi có tín hiệu vượt an toàn và đường đứt đoạn',
        'Vượt trong đường hầm',
      ],
      correctIndex: 2,
      topic: 'Tốc độ và khoảng cách',
    ),

    // --- Văn hóa và đạo đức lái xe ---
    const Question(
      id: 22,
      text:
          'Khi thấy người đi bộ đang sang đường tại vạch dành cho người đi bộ, người lái xe phải làm gì?',
      options: [
        'Bóp còi để người đi bộ nhường đường',
        'Tiếp tục đi với tốc độ hiện tại',
        'Giảm tốc độ hoặc dừng lại nhường đường cho người đi bộ',
        'Vòng tránh sang làn bên trái',
      ],
      correctIndex: 2,
      topic: 'Văn hóa và đạo đức lái xe',
    ),
    const Question(
      id: 23,
      text:
          'Khi gặp xe ưu tiên (cứu thương, cứu hỏa, cảnh sát) đang hú còi, người lái xe phải làm gì?',
      options: [
        'Tiếp tục đi bình thường',
        'Tăng tốc để tránh đường nhanh hơn',
        'Nhanh chóng nhường đường, dừng xe sát lề bên phải',
        'Đi song song để hộ tống',
      ],
      correctIndex: 2,
      isCritical: true,
      topic: 'Văn hóa và đạo đức lái xe',
    ),
    const Question(
      id: 24,
      text:
          'Hành vi bóp còi liên tục, lạng lách trong khu dân cư thể hiện điều gì?',
      options: [
        'Kỹ năng lái xe tốt',
        'Vi phạm pháp luật và thiếu văn hóa giao thông',
        'Cách báo hiệu cho người đi bộ',
        'Không ảnh hưởng gì đến người khác',
      ],
      correctIndex: 1,
      topic: 'Văn hóa và đạo đức lái xe',
    ),

    // --- Kỹ thuật lái xe ---
    const Question(
      id: 25,
      text:
          'Khi phanh khẩn cấp trên đường trơn, người lái xe mô tô nên làm gì?',
      options: [
        'Bóp phanh thật mạnh và đột ngột',
        'Chỉ dùng phanh trước',
        'Bóp phanh nhẹ và đều cả trước lẫn sau, tránh bóp đột ngột',
        'Chỉ dùng phanh sau',
      ],
      correctIndex: 2,
      topic: 'Kỹ thuật lái xe',
    ),
    const Question(
      id: 26,
      text: 'Khi đi vào đường vòng (cua), người lái xe cần làm gì?',
      options: [
        'Tăng tốc để qua nhanh',
        'Giảm tốc trước khi vào cua, không phanh giữa cua',
        'Giữ nguyên tốc độ và phanh giữa cua nếu cần',
        'Đi sát vào lề đường phía ngoài',
      ],
      correctIndex: 1,
      topic: 'Kỹ thuật lái xe',
    ),
    const Question(
      id: 27,
      text:
          'Khi xe bị thủng lốp (nổ lốp) khi đang chạy, người lái phải xử lý thế nào?',
      options: [
        'Bóp phanh đột ngột',
        'Tăng ga để đi nhanh đến nơi an toàn',
        'Giữ thăng bằng, từ từ giảm ga và dừng xe an toàn vào lề đường',
        'Bẻ lái mạnh sang bên',
      ],
      correctIndex: 2,
      topic: 'Kỹ thuật lái xe',
    ),

    // --- Sa hình ---
    const Question(
      id: 28,
      text:
          'Trong sơ đồ sa hình, xe A đang rẽ trái, xe B đang đi thẳng. Xe nào phải nhường xe nào?',
      options: [
        'Xe B nhường xe A vì xe A rẽ trái',
        'Xe A nhường xe B vì xe B đi thẳng và đến từ bên phải',
        'Xe nào đến trước thì đi trước',
        'Xe lớn hơn được ưu tiên',
      ],
      correctIndex: 1,
      topic: 'Sa hình',
    ),
    const Question(
      id: 29,
      text:
          'Tại ngã tư có đèn tín hiệu, đèn vàng bật sáng, người lái xe phải làm gì?',
      options: [
        'Tăng tốc để qua nhanh trước khi đèn đỏ',
        'Dừng lại ngay lập tức',
        'Nếu đã đến gần vạch dừng thì tiếp tục đi, nếu còn xa thì dừng lại',
        'Tiếp tục đi bình thường',
      ],
      correctIndex: 2,
      topic: 'Sa hình',
    ),
    const Question(
      id: 30,
      text: 'Xe nào được quyền đi trước tại vòng xuyến (bùng binh)?',
      options: [
        'Xe lớn hơn',
        'Xe vào vòng xuyến trước',
        'Xe đang đi trong vòng xuyến',
        'Xe từ bên phải vào',
      ],
      correctIndex: 2,
      topic: 'Sa hình',
    ),
  ];

  static List<Question> getByTopic(String topic) {
    return allQuestions.where((q) => q.topic == topic).toList();
  }

  static List<Question> getExamQuestions() {
    final list = List<Question>.from(allQuestions);
    list.shuffle();
    return list.take(25).toList();
  }
}
