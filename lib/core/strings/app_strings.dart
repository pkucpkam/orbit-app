/// Toàn bộ chuỗi hiển thị UI tiếng Việt dùng trong ứng dụng Quỹ Đạo.
/// Không hardcode chuỗi text trực tiếp trong widget.
abstract final class AppStrings {
  // ---------------------------------------------------------------------------
  // Tên ứng dụng & Định danh
  // ---------------------------------------------------------------------------
  static const String appName = 'Orbit';

  // ---------------------------------------------------------------------------
  // Thanh điều hướng chính (Bottom Tabs)
  // ---------------------------------------------------------------------------
  static const String tabOverview = 'Tổng quan';
  static const String tabTransactions = 'Giao dịch';
  static const String tabBudgets = 'Ngân sách';
  static const String tabSavings = 'Tiết kiệm';

  // ---------------------------------------------------------------------------
  // Hành động chung
  // ---------------------------------------------------------------------------
  static const String edit = 'Sửa';
  static const String delete = 'Xóa';
  static const String save = 'Lưu';
  static const String saveAndContinue = 'Lưu và thêm tiếp';
  static const String cancel = 'Hủy';
  static const String undo = 'Hoàn tác';
  static const String retry = 'Thử lại';
  static const String settings = 'Cài đặt';
  static const String reports = 'Báo cáo';
  static const String all = 'Tất cả';
  static const String confirm = 'Xác nhận';
  static const String close = 'Đóng';

  // ---------------------------------------------------------------------------
  // Báo cáo & Thống kê
  // ---------------------------------------------------------------------------
  static const String reportCategories = 'Cơ cấu theo danh mục';
  static const String reportIncomeVsExpense = 'Thu & Chi theo thời gian';
  static const String reportTopExpenses = 'Top 5 khoản chi lớn nhất';
  static const String periodMonth = 'Tháng';
  static const String periodQuarter = 'Quý';
  static const String periodYear = 'Năm';
  static const String emptyReport = 'Chưa có dữ liệu giao dịch trong kỳ này';

  // ---------------------------------------------------------------------------
  // Trạng thái chung (Loading, Empty, Error, Offline)
  // ---------------------------------------------------------------------------
  static const String emptyTransactions =
      'Chưa có giao dịch tháng này, thêm khoản đầu tiên';
  static const String emptyBudgets = 'Chưa có dự tính ngân sách cho tháng này';
  static const String emptySavings =
      'Chưa có mục tiêu tiết kiệm, hãy tạo mục tiêu đầu tiên';
  static const String errorGeneral = 'Đã xảy ra sự cố, vui lòng thử lại';
  static const String offlineBanner =
      'Đang offline, dữ liệu sẽ đồng bộ khi có mạng';

  // ---------------------------------------------------------------------------
  // Giao dịch (Thu, Chi, Chuyển ví, Tiết kiệm)
  // ---------------------------------------------------------------------------
  static const String expense = 'Chi';
  static const String income = 'Thu';
  static const String transfer = 'Chuyển ví';
  static const String saving = 'Gửi tiết kiệm';
  static const String amount = 'Số tiền';
  static const String category = 'Danh mục';
  static const String wallet = 'Ví';
  static const String destinationWallet = 'Ví nhận';
  static const String note = 'Ghi chú';
  static const String date = 'Ngày';
  static const String today = 'Hôm nay';

  // ---------------------------------------------------------------------------
  // Tổng quan & Ngân sách
  // ---------------------------------------------------------------------------
  static const String remainingToSpend = 'Còn có thể chi';
  static const String plannedExpense = 'Dự tính chi';
  static const String plannedIncome = 'Dự tính thu';
  static const String copyFromLastMonth = 'Sao chép từ tháng trước';

  /// Thông báo tỷ lệ ngân sách với ngôn ngữ trung tính, không phán xét.
  static String budgetUsageNotice({
    required int percent,
    required String category,
  }) => 'Đã dùng $percent% ngân sách $category';

  // ---------------------------------------------------------------------------
  // Tiết kiệm & Động lực
  // ---------------------------------------------------------------------------
  static const String newGoal = 'Tạo mục tiêu';
  static const String depositMore = 'Gửi thêm';
  static const String withdraw = 'Rút bớt';
  static const String onTrack = 'Đúng tiến độ';
  static const String behindTrack = 'Chậm';
  static const String overdue = 'Quá hạn';
  static const String completed = 'Hoàn thành';
  static const String monthlySavingTarget = 'Cần gom mỗi tháng';
  static const String targetAmount = 'Mục tiêu';
  static const String savedAmount = 'Đã gom';
  static const String streakToday = 'Hôm nay không chi';
  static const String streakDays = 'ngày liên tiếp';
  static const String milestoneKeepGoing = 'Tiếp tục phát huy';

  /// Tiêu đề chúc mừng theo cột mốc
  static String milestoneTitle(int milestone) {
    return switch (milestone) {
      25 => 'Khởi đầu tuyệt vời!',
      50 => 'Hơn nửa chặng đường!',
      75 => 'Rất gần đích đến!',
      100 => 'Chúc mừng bạn đã về đích!',
      _ => 'Cột mốc tuyệt vời!',
    };
  }

  /// Thông điệp động lực theo cột mốc và thời gian
  static String milestoneMessage({
    required int milestone,
    required String goalName,
    int? remainingMonths,
    int? remainingDays,
  }) {
    if (milestone >= 100) {
      return 'Bạn đã hoàn thành trọn vẹn mục tiêu "$goalName". Một cột mốc tài chính đáng tự hào!';
    }
    final timeStr = remainingMonths != null && remainingMonths > 0
        ? 'Còn $remainingMonths tháng'
        : (remainingDays != null ? 'Còn $remainingDays ngày' : '');
    final prefix = timeStr.isNotEmpty ? '$timeStr, bạn' : 'Bạn';
    return switch (milestone) {
      25 => '$prefix đã tích lũy được một phần tư chặng đường cho "$goalName".',
      50 => '$prefix đã đi được hơn nửa chặng đường cho "$goalName".',
      75 =>
        '$prefix đã đạt 75% mục tiêu "$goalName". Đích đến đang ở ngay phía trước!',
      _ => '$prefix đã đạt mốc $milestone% cho "$goalName".',
    };
  }

  // ---------------------------------------------------------------------------
  // Thông báo & Cảnh báo (Local Notifications)
  // ---------------------------------------------------------------------------
  static const String dailyChannelName = 'Nhắc ghi chép hằng ngày';
  static const String dailyChannelDescription =
      'Nhắc bạn ghi lại thu chi vào cuối ngày';
  static const String budgetChannelName = 'Cảnh báo ngân sách';
  static const String budgetChannelDescription =
      'Báo khi một danh mục chạm 80% hoặc 100% dự tính';
  static const String dailyReminderTitle = 'Đã đến giờ tổng kết ngày';
  static const String dailyReminderBody =
      'Dành 10 giây ghi lại các khoản thu chi hôm nay để giữ vững quỹ đạo tài chính.';
  static const String budgetAlertTitle = 'Cập nhật ngân sách';

  // ---------------------------------------------------------------------------
  // Xác thực & Tài khoản
  // ---------------------------------------------------------------------------
  static const String loginTitle = 'Bắt đầu hành trình';
  static const String loginSubtitle =
      'Quản lý thu chi & tích lũy theo quỹ đạo thời gian thực';
  static const String signInWithGoogle = 'Đăng nhập bằng Google';
  static const String signInWithApple = 'Đăng nhập bằng Apple';
  static const String continueWithEmail = 'Tiếp tục với Email';
  static const String signIn = 'Đăng nhập';
  static const String haveAccount = 'Đã có tài khoản';
  static const String forgotPassword = 'Quên mật khẩu?';
  static const String passwordResetSent =
      'Nếu email này đã đăng ký, bạn sẽ nhận được liên kết đặt lại mật khẩu';
  static const String togglePassword = 'Hiện hoặc ẩn mật khẩu';
  static const String authTooManyRequests =
      'Bạn đã thử nhiều lần. Vui lòng đợi ít phút rồi thử lại.';
  static const String linkGuestTitle = 'Lưu dữ liệu vào tài khoản';
  static const String linkGuestSubtitle =
      'Liên kết để không mất dữ liệu khi đổi máy hoặc gỡ ứng dụng';
  static const String createAccount = 'Tạo tài khoản mới';
  static const String continueAsGuest = 'Trải nghiệm ngay (Khách)';
  static const String email = 'Email';
  static const String password = 'Mật khẩu';
  static const String signOut = 'Đăng xuất';
  static const String deleteAccount = 'Xóa tài khoản';
  static const String profile = 'Hồ sơ';
  static const String enterEmail = 'Vui lòng nhập địa chỉ email.';
  static const String enterPassword = 'Vui lòng nhập mật khẩu.';
  static const String passwordMinLength = 'Mật khẩu phải có ít nhất 6 ký tự.';
  static const String authConfigNotFound =
      'Dịch vụ đăng nhập chưa sẵn sàng. Vui lòng thử lại sau.';
  static const String authOperationNotAllowed =
      'Cách đăng nhập này chưa được hỗ trợ. Vui lòng chọn cách khác.';
  static const String authWeakPassword =
      'Mật khẩu quá yếu (yêu cầu tối thiểu 6 ký tự).';
  static const String authEmailInUse =
      'Email này đã được đăng ký tài khoản trước đó.';
  static const String authInvalidEmail = 'Địa chỉ email không đúng định dạng.';
  static const String authUserNotFound = 'Tài khoản không tồn tại.';
  static const String authWrongPassword =
      'Mật khẩu hoặc thông tin đăng nhập không chính xác.';
  static const String authNetworkError =
      'Lỗi kết nối mạng, vui lòng kiểm tra lại đường truyền.';
  static const String authGoogleFailed =
      'Chưa đăng nhập được bằng Google. Vui lòng thử lại hoặc chọn cách khác.';
  static const String authUnknownError =
      'Đã xảy ra lỗi xác thực. Vui lòng thử lại sau.';

  // ---------------------------------------------------------------------------
  // Biểu mẫu nhập liệu & Thao tác
  // ---------------------------------------------------------------------------
  static const String addTransaction = 'Thêm giao dịch';
  static const String setBudget = 'Đặt ngân sách';
  static const String plannedAmount = 'Số tiền dự tính';
  static const String goalName = 'Tên mục tiêu';
  static const String deadline = 'Thời hạn';
  static const String selectCategory = 'Chọn danh mục';
  static const String selectWallet = 'Chọn ví';
  static const String selectGoal = 'Chọn mục tiêu';
  static const String pleaseEnterAmount = 'Vui lòng nhập số tiền lớn hơn 0';
  static const String transactionSaved = 'Đã lưu giao dịch';
  static const String transactionDeleted = 'Đã xóa giao dịch';

  // ---------------------------------------------------------------------------
  // Hướng dẫn sử dụng & Step Tutorial
  // ---------------------------------------------------------------------------
  static const String userGuide = 'Hướng dẫn sử dụng';
  static const String tutorialSteps = 'Hành trình từng bước';
  static const String featureHandbook = 'Cẩm nang tính năng';
  static const String skipGuide = 'Bỏ qua';
  static const String previousStep = 'Quay lại';
  static const String nextStep = 'Tiếp tục';
  static const String getStarted = 'Bắt đầu ngay';

  // Bước 1: Triết lý Quỹ Đạo
  static const String guideStep1Badge = '1. Triết lý Quỹ Đạo';
  static const String guideStep1Title = 'Vòng Quỹ Đạo Tài Chính';
  static const String guideStep1Desc =
      'Quỹ Đạo giúp bạn trực quan hóa tốc độ chi tiêu so với thời gian trong tháng. Vòng màu cam biểu thị tiến độ ngân sách, giúp bạn luôn chủ động trước khi tiền kịp cạn.';
  static const String guideStep1Tip =
      'Mẹo: Quan sát chỉ số "Chi được mỗi ngày" để biết hôm nay bạn có thể tiêu tối đa bao nhiêu mà vẫn an toàn.';

  // Bước 2: Ghi chép Thu & Chi
  static const String guideStep2Badge = '2. Ghi chép tức thì';
  static const String guideStep2Title = 'Thêm Giao Dịch Trong 5 Giây';
  static const String guideStep2Desc =
      'Chỉ một chạm vào nút (+) để ghi nhận Chi tiêu, Thu nhập, Chuyển ví hoặc Gửi tiết kiệm. Hỗ trợ đa dạng nguồn tiền: Tiền mặt, Ngân hàng, Ví điện tử.';
  static const String guideStep2Tip =
      'Mẹo: Đặt thói quen ghi nhận ngay sau khi thanh toán hoặc tổng kết nhanh vào 21:00 mỗi tối.';

  // Bước 3: Ngân Sách Dự Tính
  static const String guideStep3Badge = '3. Kế hoạch ngân sách';
  static const String guideStep3Title = 'Dự Tính & Hạn Mức Ngày';
  static const String guideStep3Desc =
      'Phân bổ hạn mức chi cho từng danh mục thiết yếu như Ăn uống, Mua sắm, Di chuyển. Đầu tháng mới, bạn có thể sao chép toàn bộ kế hoạch từ tháng trước chỉ với 1 chạm.';
  static const String guideStep3Tip =
      'Mẹo: Khi đạt 80% ngân sách, hệ thống sẽ gửi nhắc nhở trung tính, tôn trọng để bạn chủ động cân đối.';

  // Bước 4: Tích Lũy Cột Mốc
  static const String guideStep4Badge = '4. Tích lũy thông minh';
  static const String guideStep4Title = '4 Cột Mốc Quỹ Đạo';
  static const String guideStep4Desc =
      'Chia nhỏ mục tiêu lớn thành 4 trạm: 25%, 50%, 75% và 100%. Mỗi khi nạp thêm tiền và cán mốc, Quỹ Đạo sẽ chúc mừng và tạo thêm động lực.';
  static const String guideStep4Tip =
      'Mẹo: Thiết lập ngày hết hạn để Quỹ Đạo tự động tính số tiền cần gom mỗi tháng.';

  // Bước 5: Báo Cáo & Phân Tích
  static const String guideStep5Badge = '5. Báo cáo trực quan';
  static const String guideStep5Title = 'Báo Cáo & Phân Tích Dòng Tiền';
  static const String guideStep5Desc =
      'Theo dõi cơ cấu chi tiêu qua biểu đồ hình tròn và phân tích dòng tiền Thu - Chi theo Tháng, Quý, Năm để nhìn rõ bức tranh tài chính toàn diện.';
  static const String guideStep5Tip =
      'Mẹo: Bấm biểu tượng biểu đồ ở góc trên màn hình Tổng quan để xem báo cáo chi tiết mọi lúc.';

  // FAQ Section
  static const String faqSectionTitle = 'Câu hỏi thường gặp (FAQ)';
  static const String faq1Question =
      'Chỉ số "Chi được mỗi ngày" được tính như thế nào?';
  static const String faq1Answer =
      'Bằng số tiền còn có thể chi chia cho số ngày còn lại của tháng, tính cả hôm nay. Nếu chưa đặt dự tính chi, Orbit lấy dự tính thu trừ đi phần cần gom cho các mục tiêu.';
  static const String faq2Question =
      'Ứng dụng có dùng được khi mất kết nối mạng (offline) không?';
  static const String faq2Answer =
      'Hoàn toàn được. Mọi giao dịch được lưu cục bộ tức thì và tự động đồng bộ lên đám mây khi điện thoại có kết nối trở lại.';
  static const String faq3Question =
      'Làm sao để sao chép ngân sách sang tháng mới?';
  static const String faq3Answer =
      'Tại tab Ngân sách, chuyển sang tháng mới và nhấn nút "Sao chép từ tháng trước" để giữ nguyên kế hoạch chi tiêu nhanh chóng.';
  static const String faq4Question =
      'Các cột mốc tích lũy 25%, 50%, 75% hoạt động ra sao?';
  static const String faq4Answer =
      'Khi bạn nạp tiền vào mục tiêu tiết kiệm, hệ thống tính toán tỷ lệ hoàn thành và kích hoạt lời chúc mừng khích lệ khi vượt qua từng cột mốc.';

  // ---------------------------------------------------------------------------
  // Ngày tháng
  // ---------------------------------------------------------------------------
  static const String yesterday = 'Hôm qua';

  /// Tên thứ, bắt đầu từ thứ Hai như [DateTime.weekday].
  static const List<String> weekdays = <String>[
    'Thứ Hai',
    'Thứ Ba',
    'Thứ Tư',
    'Thứ Năm',
    'Thứ Sáu',
    'Thứ Bảy',
    'Chủ Nhật',
  ];

  static String monthLabel(int month, int year) => 'Tháng $month/$year';
  static String quarterLabel(int quarter, int year) => 'Quý $quarter/$year';
  static String yearLabel(int year) => 'Năm $year';
  static String shortMonth(int month) => 'T$month';
  static String dayOfMonth(int day) => 'Ngày $day';
  static String daysLeft(int days) => 'Còn $days ngày';

  static const String previousPeriod = 'Kỳ trước';
  static const String nextPeriod = 'Kỳ sau';
  static const String backToCurrent = 'Về hiện tại';

  // ---------------------------------------------------------------------------
  // Giới thiệu & Thiết lập ban đầu
  // ---------------------------------------------------------------------------
  static const String welcomeSlide1Title = 'Ghi trong vài giây';
  static const String welcomeSlide1Description =
      'Chạm nút cộng, nhập số tiền, chọn danh mục. Có mạng hay không đều ghi được.';
  static const String welcomeSlide2Title = 'Biết mình còn chi được bao nhiêu';
  static const String welcomeSlide2Description =
      'Đặt dự tính cho từng danh mục và xem mỗi ngày còn có thể chi bao nhiêu.';
  static const String welcomeSlide3Title = 'Tiến dần đến mục tiêu';
  static const String welcomeSlide3Description =
      'Chia mục tiêu lớn thành bốn cột mốc và biết mỗi tháng cần gom bao nhiêu.';
  static const String setupTitle = 'Thiết lập ban đầu';
  static const String setupSubtitle =
      'Chỉ một bước nữa là xong. Bạn có thể đổi lại trong phần Cài đặt.';
  static const String yourName = 'Tên của bạn';
  static const String yourNameHint = 'Orbit nên gọi bạn là gì?';
  static const String enterName = 'Vui lòng nhập tên.';
  static const String defaultUserName = 'Bạn';
  static const String firstWallet = 'Ví đầu tiên';
  static const String defaultWalletName = 'Tiền mặt';
  static const String currentBalance = 'Số dư hiện tại';
  static const String monthStartDay = 'Ngày bắt đầu tháng';
  static const String monthStartDayHint =
      'Chọn ngày nhận lương nếu bạn muốn tính chi tiêu theo kỳ lương.';
  static const String finishSetup = 'Hoàn tất';

  // ---------------------------------------------------------------------------
  // Tổng quan
  // ---------------------------------------------------------------------------
  static String greeting(String name) =>
      name.isEmpty ? 'Xin chào' : 'Chào $name';
  static String usedPercent(int percent) => 'Đã dùng $percent%';
  static String dailyAllowance(String amount, int days) =>
      'Mỗi ngày có thể chi $amount trong $days ngày còn lại';
  static const String monthEnded = 'Tháng này đã kết thúc';
  static const String overPlan = 'Vượt dự tính';
  static const String budgetPrompt =
      'Đặt dự tính để biết tháng này còn có thể chi bao nhiêu.';
  static const String planned = 'Dự tính';
  static const String actual = 'Thực tế';
  static const String balanceShort = 'Dư';
  static const String plannedVersusActual = 'Dự tính và thực tế';
  static const String balanceDifference = 'Dư thực tế so với dự tính';
  static const String recentTransactions = 'Giao dịch gần đây';
  static const String loggedToday = 'Đã ghi hôm nay';
  static String longestStreak(int days) => 'Dài nhất: $days ngày';

  // ---------------------------------------------------------------------------
  // Giao dịch
  // ---------------------------------------------------------------------------
  static const String currencySymbol = '₫';
  static const String savingShort = 'Tiết kiệm';
  static const String withdrawal = 'Rút tiết kiệm';
  static const String editTransaction = 'Sửa giao dịch';
  static const String uncategorized = 'Chưa phân loại';
  static const String pendingSync = 'Đang chờ đồng bộ';
  static const String deleteDigit = 'Xóa một chữ số';
  static const String searchTransactions = 'Tìm theo ghi chú, danh mục';
  static const String clearSearch = 'Xóa nội dung tìm kiếm';
  static const String clearFilters = 'Bỏ bộ lọc';
  static const String noMatchingTransactions =
      'Không có giao dịch nào khớp với bộ lọc';
  static const String needWallet = 'Bạn cần có ít nhất một ví';
  static const String needSecondWallet =
      'Bạn cần thêm một ví nữa để chuyển tiền';
  static const String needCategory = 'Vui lòng chọn danh mục';
  static const String needGoal = 'Bạn chưa có mục tiêu tiết kiệm nào';
  static const String sameWalletTransfer = 'Ví nhận phải khác ví chuyển';
  static String savedAmountNotice(String amount) => 'Đã lưu $amount';
  static String goalBalanceTooLow(String goalName) =>
      'Số tiền trong "$goalName" không đủ để thực hiện';

  static String transactionTypeLabel(
    String type, {
    bool isWithdrawal = false,
  }) => switch (type) {
    'income' => income,
    'expense' => expense,
    'transfer' => transfer,
    _ => isWithdrawal ? withdrawal : saving,
  };

  static const List<String> csvHeaders = <String>[
    'Ngày',
    'Loại',
    'Số tiền',
    'Danh mục',
    'Ví',
    'Ví nhận',
    'Mục tiêu',
    'Ghi chú',
  ];

  // ---------------------------------------------------------------------------
  // Ngân sách
  // ---------------------------------------------------------------------------
  static const String deleteBudget = 'Bỏ dự tính này';
  static const String allCategoriesPlanned =
      'Mọi danh mục đều đã có dự tính trong tháng này.';
  static const String nothingToCopy = 'Không có dự tính mới để sao chép';
  static String budgetsCopied(int count) => 'Đã sao chép $count dự tính';
  static String lastMonthActual(String amount) =>
      'Thực tế tháng trước: $amount';
  static String budgetLeft(String amount) => 'Còn $amount';
  static String overBudgetBy(String amount) => 'Vượt $amount';
  static const String incomeReached = 'Đã đạt dự tính';
  static String incomeExpected(String amount) => 'Chờ thêm $amount';

  // ---------------------------------------------------------------------------
  // Mục tiêu tiết kiệm
  // ---------------------------------------------------------------------------
  static const String activeGoals = 'Đang theo đuổi';
  static const String completedGoals = 'Đã hoàn thành';
  static const String archivedGoals = 'Đã lưu trữ';
  static const String noActiveGoals = 'Hiện không có mục tiêu nào đang chạy.';
  static const String totalSaved = 'Tổng đã gom';
  static const String neededThisMonth = 'Cần gom mỗi tháng';
  static const String editGoal = 'Sửa mục tiêu';
  static const String goalNameHint = 'Ví dụ: Du lịch Đà Lạt';
  static const String enterGoalName = 'Vui lòng nhập tên mục tiêu';
  static const String goalTargetAmount = 'Số tiền cần đạt';
  static const String alreadySaved = 'Số đã có sẵn (nếu có)';
  static const String savedOverTarget =
      'Số đã có sẵn cần nhỏ hơn số tiền cần đạt';
  static const String goalNotFound = 'Không tìm thấy mục tiêu này';
  static const String goalHistory = 'Lịch sử gửi và rút';
  static const String emptyGoalHistory = 'Chưa có lần gửi hay rút nào.';
  static const String remaining = 'Còn thiếu';
  static const String archive = 'Lưu trữ';
  static const String archiveGoal = 'Lưu trữ mục tiêu';
  static const String archiveGoalMessage =
      'Mục tiêu sẽ được cất vào mục Đã lưu trữ. Lịch sử và số tiền đã gom vẫn được giữ nguyên.';
  static String monthlyNeeded(String amount) => 'Cần gom $amount mỗi tháng';
  static String milestoneBadge(int milestone) =>
      milestone >= 100 ? 'HOÀN THÀNH 100%' : 'CỘT MỐC $milestone%';

  static const List<String> goalEmojis = <String>[
    '🎯',
    '✈️',
    '🏠',
    '🚗',
    '🏍️',
    '💻',
    '📱',
    '💍',
    '🎓',
    '👶',
    '🏥',
    '🛟',
    '🎁',
    '📷',
  ];

  // ---------------------------------------------------------------------------
  // Báo cáo
  // ---------------------------------------------------------------------------
  static const String totalExpense = 'Tổng chi';
  static const String other = 'Khác';
  static const String reportNote =
      'Chuyển ví và gửi tiết kiệm không tính vào thu hay chi.';

  // ---------------------------------------------------------------------------
  // Cài đặt
  // ---------------------------------------------------------------------------
  static const String manage = 'Quản lý';
  static const String remindersAndSecurity = 'Nhắc nhở và bảo mật';
  static const String data = 'Dữ liệu';
  static const String account = 'Tài khoản';
  static const String guestAccount = 'Tài khoản khách';
  static const String wallets = 'Ví';
  static const String categories = 'Danh mục';
  static const String hidden = 'Đã ẩn';
  static const String hide = 'Ẩn';
  static const String restore = 'Khôi phục';
  static const String showMore = 'Xem thêm';
  static const String color = 'Màu';
  static const String reorder = 'Kéo để sắp xếp';
  static const String dailyReminder = 'Nhắc ghi chép hằng ngày';
  static const String reminderTime = 'Giờ nhắc';
  static const String exportCsv = 'Xuất CSV';
  static const String exportCsvHint = 'Mở được bằng Excel và Google Trang tính';
  static const String nothingToExport =
      'Không có giao dịch trong khoảng ngày này';
  static const String recalculate = 'Tính lại số liệu tháng';
  static const String recalculateHint =
      'Dùng khi tổng thu chi không khớp với danh sách giao dịch';
  static const String recalculated = 'Đã tính lại số liệu';
  static const String changeStartDayMessage =
      'Orbit sẽ xếp lại toàn bộ giao dịch theo ngày bắt đầu tháng mới. Bước này cần có mạng.';
  static const String needsNetwork =
      'Chưa thực hiện được. Vui lòng kiểm tra kết nối mạng rồi thử lại.';
  static const String signOutMessage =
      'Dữ liệu đã đồng bộ vẫn an toàn trong tài khoản của bạn.';
  static const String guestSignOutMessage =
      'Bạn đang dùng tài khoản khách. Đăng xuất sẽ mất toàn bộ dữ liệu, trừ khi bạn lưu vào tài khoản trước.';
  static const String deleteAccountMessage =
      'Toàn bộ giao dịch, ví, dự tính và mục tiêu sẽ bị xóa vĩnh viễn và không thể khôi phục. Bạn nên xuất CSV trước nếu cần giữ lại.';
  static const String deleteAccountAgree =
      'Tôi hiểu dữ liệu sẽ bị xóa vĩnh viễn';
  static const String deleteAccountConfirm = 'Xóa vĩnh viễn';

  // Khóa ứng dụng
  static const String appLock = 'Khóa bằng vân tay hoặc khuôn mặt';
  static const String appLockHint = 'Khóa lại sau 1 phút rời ứng dụng';
  static const String appLockReason = 'Xác thực để mở Orbit';
  static const String appLockUnavailable =
      'Thiết bị chưa cài vân tay, khuôn mặt hoặc mã khóa màn hình';
  static const String appLockFailed = 'Chưa xác thực được, vui lòng thử lại';
  static const String appLockedTitle = 'Orbit đang khóa';
  static const String unlock = 'Mở khóa';

  // Ví
  static const Map<String, String> walletTypeLabels = <String, String>{
    'cash': 'Tiền mặt',
    'bank': 'Ngân hàng',
    'ewallet': 'Ví điện tử',
  };
  static const String totalBalance = 'Tổng số dư';
  static const String addWallet = 'Thêm ví';
  static const String editWallet = 'Sửa ví';
  static const String walletName = 'Tên ví';
  static const String enterWalletName = 'Vui lòng nhập tên ví';
  static const String initialBalance = 'Số dư ban đầu';
  static const String initialBalanceHint =
      'Đổi số dư ban đầu sẽ điều chỉnh số dư hiện tại đúng bằng phần chênh lệch.';
  static const String lastWallet = 'Cần giữ lại ít nhất một ví đang dùng';

  // Danh mục
  static const String addCategory = 'Thêm danh mục';
  static const String editCategory = 'Sửa danh mục';
  static const String categoryName = 'Tên danh mục';
  static const String enterCategoryName = 'Vui lòng nhập tên danh mục';
  static const List<String> categoryEmojis = <String>[
    '🍜',
    '☕',
    '🛒',
    '🚗',
    '⛽',
    '🏠',
    '💡',
    '📱',
    '🛍️',
    '🎮',
    '🎬',
    '💊',
    '🏃',
    '📚',
    '👶',
    '🐶',
    '🎁',
    '✈️',
    '💰',
    '💼',
    '📈',
  ];

  // ---------------------------------------------------------------------------
  // Giao dịch định kỳ
  // ---------------------------------------------------------------------------
  static const String recurring = 'Giao dịch định kỳ';
  static const String addRecurring = 'Thêm định kỳ';
  static const String editRecurring = 'Sửa định kỳ';
  static const String deleteRecurring = 'Xóa định kỳ này';
  static const String emptyRecurring =
      'Tự ghi các khoản lặp lại như lương, tiền nhà, gói thuê bao';
  static const String frequency = 'Lặp lại';
  static const Map<String, String> frequencyLabels = <String, String>{
    'weekly': 'Hằng tuần',
    'monthly': 'Hằng tháng',
    'yearly': 'Hằng năm',
  };
  static const String nextDate = 'Ngày ghi tiếp theo';
  static const String paused = 'Đang tạm dừng';
  static const String recurringActive = 'Đang bật';
  static const String recurringHint =
      'Khoản đến hạn được ghi khi bạn mở ứng dụng';
  static String nextOccurrence(String date) => 'Tiếp theo $date';
  static String recurringPosted(int count) =>
      'Đã ghi $count giao dịch định kỳ đến hạn';

  // Khoản chi cố định: tick khi đã chi
  static const String fixedExpenses = 'Khoản chi cố định';
  static const String manageFixedExpenses = 'Quản lý';
  static const String addFixedExpense = 'Thêm khoản cố định';
  static const String editFixedExpense = 'Sửa khoản cố định';
  static const String deleteFixedExpense = 'Xóa khoản này';
  static const String emptyFixedExpenses =
      'Liệt kê tiền nhà, điện, mạng... Chi xong thì tick để trừ tiền ví';
  static const String fixedExpenseName = 'Tên khoản';
  static const String fixedExpenseNameHint = 'Ví dụ: Tiền nhà';
  static const String dueDay = 'Hạn hằng tháng';
  static const String fixedExpenseAllPaid = 'Đã chi đủ';
  static const String fixedExpensePaidElsewhere =
      'Khoản này đã được ghi nhưng ngày đã dời sang tháng khác';
  static String fixedExpenseProgress(int paid, int total) =>
      'Đã chi $paid/$total khoản';
  static String fixedExpenseRemaining(String amount) => 'Còn phải chi $amount';
  static String fixedExpensePaid(String name, String amount) =>
      '$name: đã trừ $amount';
  static String fixedExpenseRefunded(String name, String amount) =>
      '$name: đã hoàn $amount';
  static String dueOn(String date) => 'Hạn $date';
  static String paidOn(String date) => 'Đã chi $date';

  // Minh họa và cẩm nang trong màn Hướng dẫn
  static const String guidePreviewDaily = 'Chi được mỗi ngày: 250.000 ₫';
  static const String guidePreviewQuickAdd = 'Thêm trong 5 giây';
  static const String guidePreviewFood = 'Ăn uống';
  static const String guidePreviewTransport = 'Di chuyển';
  static const String guidePreviewShopping = 'Mua sắm';
  static const String guidePreviewIncome = 'Thu nhập: 15.000.000 ₫';
  static const String guidePreviewExpense = 'Chi tiêu: 8.500.000 ₫';
  static const String handbook1Title = 'Vòng Quỹ Đạo & Hạn mức ngày';
  static const String handbook2Title = 'Ghi chép Thu - Chi - Chuyển ví';
  static const String handbook3Title = 'Ngân sách & Sao chép nhanh';
  static const String handbook4Title = 'Tích lũy & 4 Cột mốc Quỹ đạo';
  static const String handbook5Title = 'Báo cáo & Xu hướng chi tiêu';
  static const String handbook1Body =
      'Vòng quỹ đạo đối chiếu thời gian đã trôi qua với tiến độ chi tiêu thực tế. Số còn có thể chi đã trừ sẵn các khoản cố định bạn chưa trả.';
  static const String handbook2Body =
      'Phân loại nguồn tiền rõ ràng giữa Tiền mặt, Ngân hàng, Ví điện tử. Số dư ví, tổng tháng và mục tiêu được cập nhật cùng lúc nên luôn khớp nhau.';
  static const String handbook3Body =
      'Lập kế hoạch chi tiêu theo danh mục đầu tháng. Sử dụng tính năng "Sao chép từ tháng trước" để tiết kiệm thời gian lên ngân sách định kỳ.';
  static const String handbook4Body =
      'Theo dõi hành trình hoàn thành mục tiêu tài chính tại các mốc 25%, 50%, 75% và 100%. Ứng dụng tự tính số tiền cần tích lũy mỗi tháng.';
  static const String handbook5Body =
      'Trực quan hóa tỷ trọng các danh mục chi nhiều nhất và dòng tiền thuần theo chu kỳ Tháng, Quý, Năm để tối ưu tài chính cá nhân.';

  static const String handbook6Title = 'Khoản cố định & Giao dịch định kỳ';
  static const String handbook6Body =
      'Khoản chi cố định: liệt kê tiền nhà, điện, mạng rồi tick khi đã trả để trừ tiền ví. Giao dịch định kỳ: ứng dụng tự ghi khi đến ngày, hợp với lương hoặc gói thuê bao. Mỗi khoản chỉ nên tạo ở một nơi.';
  static const String handbook7Title = 'Nhắc nhở đúng lúc';
  static const String handbook7Body =
      'Buổi tối được nhắc nếu hôm đó chưa ghi gì, và được nhắc trước một ngày khi khoản cố định sắp đến hạn. Đổi giờ hoặc tắt trong Cài đặt.';
  static const String handbook8Title = 'Bảo mật & Dữ liệu của bạn';
  static const String handbook8Body =
      'Khóa ứng dụng bằng vân tay hoặc khuôn mặt để che số dư, kể cả ở màn hình đa nhiệm. Xuất CSV để mở bằng Excel, hoặc xóa tài khoản cùng toàn bộ dữ liệu khi cần.';

  // Câu động lực và tổng kết tháng
  static const String moodJustStarted =
      'Tháng mới, ghi khoản đầu tiên để bắt đầu nhé.';
  static const String moodNoPlan =
      'Bạn đang ghi chép đều, thử đặt dự tính nhé.';
  static const String moodComfortable = 'Bạn đang đi đúng quỹ đạo của tháng.';
  static const String moodNearLimit =
      'Sắp chạm dự tính, bạn có thể cân đối lại các khoản còn lại.';
  static const String moodOverLimit =
      'Tháng này chi nhiều hơn dự tính, bạn có thể điều chỉnh kế hoạch.';
  static const String monthRecap = 'Tổng kết tháng';
  static String recapAbovePlan(String amount) =>
      'Dư nhiều hơn dự tính $amount.';
  static String recapBelowPlan(String amount) => 'Dư ít hơn dự tính $amount.';
  static String recapGoalGain(String goalName, int percent) =>
      '"$goalName" tiến thêm $percent%.';
  static const String recapSuggestPlan =
      'Gợi ý: đặt dự tính cho tháng sau để dễ theo dõi hơn.';
  static const String recapSuggestAdjust =
      'Gợi ý: xem lại danh mục vượt dự tính và chỉnh cho sát thực tế hơn.';
  static const String recapSuggestKeep =
      'Gợi ý: sao chép dự tính này sang tháng sau.';
  static const String overdueHint =
      'Mục tiêu đã quá hạn. Bạn có thể dời hạn để chia nhỏ số tiền cần gom.';

  // Để dành cho khoản cố định, lỗi đồng bộ, ẩn ví
  static String reservedForFixed(String amount) =>
      'Đã để dành $amount cho khoản cố định chưa chi';
  static String fixedExpenseShortfall(String amount) =>
      'Khoản cố định chưa chi nhiều hơn phần còn lại $amount';
  static const String understood = 'Đã hiểu';
  static const String changeRejected =
      'Có thay đổi không đồng bộ được nên đã được hoàn lại. Bạn kiểm tra và ghi lại nhé.';
  static const String hideWallet = 'Ẩn ví';
  static const String hideWalletTitle = 'Ví này vẫn còn số dư';
  static String hideWalletMessage(String amount) =>
      'Ẩn ví thì $amount không còn tính vào tổng số dư. Bạn có thể chuyển tiền sang ví khác trước.';
  static String walletInUse(int count) =>
      '$count khoản cố định hoặc định kỳ đang dùng ví này. Hãy đổi ví cho các khoản đó trước.';

  // Nhắc hạn và số tiền thay đổi của khoản cố định
  static const String fixedChannelName = 'Khoản cố định đến hạn';
  static const String fixedChannelDescription =
      'Nhắc trước một ngày khi khoản cố định sắp đến hạn';
  static const String fixedReminder = 'Nhắc khoản cố định';
  static const String fixedReminderHint = '9 giờ sáng hôm trước ngày đến hạn';
  static const String fixedReminderTitle = 'Khoản cố định sắp đến hạn';
  static String fixedReminderBody(String names, {required bool isDueToday}) =>
      isDueToday ? 'Hạn hôm nay: $names' : 'Hạn ngày mai: $names';
  static const String variableAmount = 'Số tiền thay đổi mỗi tháng';
  static const String variableAmountHint =
      'Hỏi số thực trả khi tick, hợp với tiền điện, nước';
  static const String actualPaidAmount = 'Số tiền thực trả';
  static const String confirmPaid = 'Đã chi';
  static String approximately(String amount) => '~$amount';
}
