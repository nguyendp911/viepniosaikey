import Foundation

/// Separate settings key: no migration/reset of Everyday 7 or earlier settings.
struct VietnameseAutoCorrectSettings: Codable, Equatable {
    var restoreAccents = true
    var mode = "careful"
    static var current: Self {
        get {
            guard let data=KeyboardSettings.defaults.data(forKey:"viepnaikey.autocorrect.vi"),
                  var value=try? JSONDecoder().decode(Self.self,from:data) else{return .init()}
            if !["off","suggest","careful","advanced"].contains(value.mode){value.mode="careful"}
            return value
        }
        set {if let data=try? JSONEncoder().encode(newValue){KeyboardSettings.defaults.set(data,forKey:"viepnaikey.autocorrect.vi")}}
    }
}
enum VietnameseAutoCorrect {
    struct Choice:Equatable {let text:String;let automatic:Bool}
    // Curated high-frequency forms with strong Vietnamese spelling evidence.
    static let frequent:[String:String]=[
        "khong":"không","nhieu":"nhiều","nhung":"những","duoc":"được","nguoi":"người","thuong":"thương",
        "tieng":"tiếng","viet":"việt","tiengviet":"tiếng việt","chuyen":"chuyện","chung":"chúng",
        "tuong":"tưởng","muon":"muốn","buon":"buồn","khoe":"khỏe","nghia":"nghĩa","nguyen":"nguyên",
        "nhan":"nhắn","thich":"thích","biet":"biết","tung":"từng","trong":"trong","xong":"xong",
        "dang":"đang","cung":"cũng","cua":"của","nhu":"như","truoc":"trước",
        "sau":"sau","luon":"luôn","nhat":"nhất","mot":"một",
        "chuc":"chúc","cam":"cảm","on":"ơn","toi":"tôi","minh":"mình",
        "hom":"hôm","ngay":"ngày","lam":"làm","chua":"chưa","ne":"nè","gi":"gì","nhe":"nhé",
        "qua":"quá","rat":"rất","met":"mệt","nho":"nhớ","nua":"nữa","vay":"vậy","dung":"đừng"
    ]
    // A smaller set is safe even at sentence start; ambiguous forms remain
    // suggestions unless supported by a phrase or the explicit advanced mode.
    static let strong:Set<String>=["khong","nhieu","duoc","nguoi","thuong","tieng","muon","khoe","thich","biet","truoc","luon","chuc","met","nhe"]
    // Two-word patterns disambiguate a word that could not be corrected
    // on its first space, e.g. hom + nay. Only called on a verified owned pair.
    static let pairPatterns:[String:String] = [
        "hom nay":"hôm nay","hom qua":"hôm qua","cam on":"cảm ơn","xin chao":"xin chào",
        "xin loi":"xin lỗi","toi muon":"tôi muốn","toi dang":"tôi đang","minh muon":"mình muốn",
        "minh dang":"mình đang","ngay mai":"ngày mai","bay gio":"bây giờ","bao gio":"bao giờ",
        "bao nhieu":"bao nhiêu","chuc mung":"chúc mừng","sinh nhat":"sinh nhật","tieng viet":"tiếng việt",
        "hanh phuc":"hạnh phúc","suc khoe":"sức khỏe","cong viec":"công việc","gia dinh":"gia đình",
        "mot ngay":"một ngày","mot chut":"một chút","moi nguoi":"mọi người","rat vui":"rất vui",
        "rat nhieu":"rất nhiều","gap lai":"gặp lại","hen gap":"hẹn gặp","ngu ngon":"ngủ ngon",
        "di lam":"đi làm","di hoc":"đi học","di choi":"đi chơi","ve nha":"về nhà"
    ]
    static func pairRecovery(previous:String,current:String,settings:VietnameseAutoCorrectSettings,protected:Set<String>=[],feedback:TypingProFeedback=TypingProFeedback())->String? {
        guard settings.restoreAccents,["careful","advanced"].contains(settings.mode),previous.allSatisfy(\.isASCII),
              previous.allSatisfy(\.isLetter),current.allSatisfy(\.isLetter),
              previous.count<=24,current.count<=24,previous != previous.uppercased(),
              !protected.contains(previous.lowercased()),!protected.contains(current.lowercased()),
              let target=pairPatterns[TypingProText.fold(previous)+" "+TypingProText.fold(current)] else{return nil}
        let parts=target.split(separator:" ").map(String.init)
        guard parts.count==2,parts[0] != previous.lowercased(),
              current.allSatisfy(\.isASCII) || parts[1]==current.lowercased(),
              !feedback.rejects(previous,parts[0]),!feedback.rejects(current,parts[1]) else{return nil}
        return preserveCase(parts[0],source:previous)+" "+preserveCase(parts[1],source:current)
    }
    // Contextual spelling (not accent restoration). Only exact local phrases
    // are eligible for automatic edits; a valid word alone is never enough.
    static let contextualSpelling:[String:[String:String]] = {
        let entries:[(String,String,String)] = [
            ("không","giám","dám"),
            ("chẳng","giám","dám"),
            ("chưa","giám","dám"),
            ("đâu","giám","dám"),
            ("nào","giám","dám"),
            ("khó","giám","dám"),
            ("không","dámg","dám"),
            ("chia","sẽ","sẻ"),
            ("san","sẽ","sẻ"),
            ("chăm","xóc","sóc"),
            ("chăm","sót","sóc"),
            ("cảm","súc","xúc"),
            ("suy","ngỉ","nghĩ"),
            ("suy","ngĩ","nghĩ"),
            ("giữ","dìn","gìn"),
            ("bổ","xung","sung"),
            ("sắp","sếp","xếp"),
            ("sắp","xép","xếp"),
            ("sắp","xếpp","xếp"),
            ("cố","gắnng","gắng"),
            ("cố","gắngg","gắng"),
            ("cẩn","thẩn","thận"),
            ("cẩn","thậnn","thận"),
            ("chúc","mừn","mừng"),
            ("vất","vã","vả"),
            ("sơ","xuất","suất"),
            ("sơ","xót","sót"),
            ("thiếu","xót","sót"),
            ("sai","xót","sót"),
            ("xuất","xắc","sắc"),
            ("xuất","sắt","sắc"),
            ("đề","suất","xuất"),
            ("đột","suất","xuất"),
            ("năng","xuất","suất"),
            ("năng","xuấtt","suất"),
            ("xác","xuất","suất"),
            ("xác","xuấtt","suất"),
            ("lãi","xuất","suất"),
            ("lãi","xuấtt","suất"),
            ("sơ","suấtt","suất"),
            ("chính","tã","tả"),
            ("chính","tạ","tả"),
            ("chính","tảa","tả"),
            ("trân","trộng","trọng"),
            ("chân","thàng","thành"),
            ("thành","côngg","công"),
            ("kỉ","niệmm","niệm"),
            ("kỷ","niệmm","niệm"),
            ("kĩ","năngg","năng"),
            ("kỹ","năngg","năng"),
            ("sức","khoẽ","khỏe"),
            ("mạnh","khoẽ","khỏe"),
            ("mạnh","khoẻe","khỏe"),
            ("hạnh","phúcc","phúc"),
            ("chân","thậc","thật"),
            ("thành","thậc","thật"),
            ("thật","lòmg","lòng"),
            ("thật","lònh","lòng"),
            ("nhiệm","vụu","vụ"),
            ("khuyến","khíchh","khích"),
            ("khuyến","khít","khích"),
            ("quan","tâmm","tâm"),
            ("tôn","trộng","trọng"),
            ("tin","tưởg","tưởng"),
            ("tin","tưỡng","tưởng"),
            ("tưởng","tượg","tượng"),
            ("hi","vộng","vọng"),
            ("hy","vộng","vọng"),
            ("gặp","lạii","lại"),
            ("giải","quyếc","quyết"),
            ("giải","quyếtt","quyết"),
            ("quyết","địh","định"),
            ("quyết","địng","định"),
            ("điều","kiệng","kiện"),
            ("điều","kiệnn","kiện"),
            ("đặc","biệc","biệt"),
            ("đặc","biệtt","biệt"),
            ("phân","biệc","biệt"),
            ("phân","tícht","tích"),
            ("phân","tíchh","tích"),
            ("thực","hiệng","hiện"),
            ("thực","hiệnn","hiện"),
            ("hướng","dẩn","dẫn"),
            ("chỉ","dẩn","dẫn"),
            ("chỉ","dẫnn","dẫn"),
            ("giới","thiệuu","thiệu"),
            ("giải","thít","thích"),
            ("giải","thíchh","thích"),
            ("bảo","vệe","vệ"),
            ("bảo","quảnn","quản"),
            ("bảo","đãm","đảm"),
            ("đảm","bão","bảo"),
            ("đảm","bảoo","bảo"),
            ("bảo","hiễm","hiểm"),
            ("nguy","hiễm","hiểm"),
            ("an","toàng","toàn"),
            ("an","toànn","toàn"),
            ("cộng","đồmg","đồng"),
            ("cộng","đồg","đồng"),
            ("cộng","đồngg","đồng"),
            ("lập","trìng","trình"),
            ("lập","trìh","trình"),
            ("chương","trìng","trình"),
            ("chương","trìh","trình"),
            ("ứng","dụg","dụng"),
            ("ứng","dụngg","dụng"),
            ("sử","dụngg","dụng")
        ]
        var result:[String:[String:String]]=[:]
        for (prefix,source,target) in entries { result[source,default:[:]][prefix]=target }
        return result
    }()
    static let contextualPairs:[String:String] = [
        "sử lý":"xử lý",
        "xữ lý":"xử lý",
        "xử dụng":"sử dụng",
        "sữ dụng":"sử dụng",
        "trân thành":"chân thành",
        "chân trọng":"trân trọng",
        "nổ lực":"nỗ lực",
        "nổ lức":"nỗ lực",
        "xắp xếp":"sắp xếp",
        "xắp đặt":"sắp đặt",
        "dữ gìn":"giữ gìn",
        "dữ dìn":"giữ gìn",
        "dành giật":"giành giật",
        "giành dụm":"dành dụm",
        "sẳn sàng":"sẵn sàng",
        "sẳn lòng":"sẵn lòng",
        "sẳn có":"sẵn có",
        "sữ chữa":"sửa chữa",
        "xữa chữa":"sửa chữa",
        "chuyễn đổi":"chuyển đổi",
        "chuyễn giao":"chuyển giao",
        "kễ chuyện":"kể chuyện",
        "kễ lại":"kể lại",
        "sót xa":"xót xa",
        "sót thương":"xót thương",
        "dấu diếm":"giấu giếm",
        "giấu diếm":"giấu giếm",
        "dấu giếm":"giấu giếm",
        "hổ trợ":"hỗ trợ",
        "hổn hợp":"hỗn hợp",
        "hổn loạn":"hỗn loạn",
        "chẵng hạn":"chẳng hạn",
        "chẵng lẽ":"chẳng lẽ",
        "dể dàng":"dễ dàng",
        "dể chịu":"dễ chịu",
        "dể hiểu":"dễ hiểu",
        "dể thương":"dễ thương",
        "rỏ ràng":"rõ ràng",
        "rỏ nghĩa":"rõ nghĩa",
        "thỏa mản":"thỏa mãn",
        "mản nguyện":"mãn nguyện",
        "thỏa thuậng":"thỏa thuận",
        "bãn thân":"bản thân",
        "lảnh đạo":"lãnh đạo",
        "lảnh thổ":"lãnh thổ",
        "sỉ diện":"sĩ diện",
        "sỉ quan":"sĩ quan",
        "bác sỉ":"bác sĩ",
        "nhạc sỉ":"nhạc sĩ",
        "dã từ":"giã từ"
    ]
    // "Không giám" normally means "không dám", but "không giám sát"
    // is legitimate. Existing right context wins, and the next typed word
    // can restore a speculative correction without touching unrelated text.
    static let giamContinuations:Set<String> = ["sát","định","hộ"]
    static func continuationRecovery(original:String,corrected:String,current:String,settings:VietnameseAutoCorrectSettings,protected:Set<String>=[],feedback:TypingProFeedback=TypingProFeedback())->String? {
        guard ["careful","advanced"].contains(settings.mode),
              original.lowercased()=="giám",corrected.lowercased()=="dám",
              giamContinuations.contains(current.lowercased()),
              !protected.contains(corrected.lowercased()),!protected.contains(current.lowercased()),
              !feedback.rejects(corrected,original) else{return nil}
        return original+" "+current
    }
    static func contextualPairRecovery(previous:String,current:String,settings:VietnameseAutoCorrectSettings,protected:Set<String>=[],feedback:TypingProFeedback=TypingProFeedback())->String? {
        guard ["careful","advanced"].contains(settings.mode),previous.allSatisfy(\.isLetter),current.allSatisfy(\.isLetter),
              previous.count<=24,current.count<=24,previous != previous.uppercased(),current != current.uppercased(),
              current.first?.isUppercase != true,
              !protected.contains(previous.lowercased()),!protected.contains(current.lowercased()),
              let target=contextualPairs[previous.lowercased()+" "+current.lowercased()] else{return nil}
        let parts=target.split(separator:" ").map(String.init)
        guard parts.count==2,!feedback.rejects(previous,parts[0]),!feedback.rejects(current,parts[1]) else{return nil}
        return preserveCase(parts[0],source:previous)+" "+preserveCase(parts[1],source:current)
    }
    // Compact local language model trained once from curated Vietnamese
    // examples, with bounded 1-4 word context and explicit completions.
    static let modelCorpus:[String] = """
    anh không dám nói
    em không dám hỏi
    tôi không dám chắc
    không giám sát công việc
    không giám định tài sản
    có vẻ đang buồn
    có vẻ rất vui
    có vẻ không ổn
    có vẻ hơi mệt
    có vẻ như vậy
    có vẽ tranh không
    anh sẽ cố gắng hơn
    em sẽ cố gắng hết sức
    cố gắn cái này vào
    cố gắn lại chiếc chân
    dành thời gian cho em
    dành thời gian cho gia đình
    giành chiến thắng
    giành quyền kiểm soát
    anh rất chân thành
    chân thành cảm ơn bạn
    trân trọng cảm ơn
    trân trọng kính chào
    em ăn gì chưa nè
    em ăn cơm chưa
    anh ăn cơm chưa
    em ăn tối chưa
    em đang làm gì vậy
    anh đang làm gì đó
    em đang ở đâu vậy
    anh đang trên đường về
    anh sẽ về sớm thôi
    em có muốn đi chơi không
    em có muốn ăn gì không
    hôm nay em có mệt không
    hôm nay công việc thế nào
    hôm nay trời đẹp quá
    ngày mai mình gặp nhau nhé
    tối nay em có rảnh không
    chúc em ngủ ngon nhé
    chúc bạn một ngày tốt lành
    chúc bạn luôn vui vẻ
    anh nhớ em nhiều lắm
    em nhớ anh nhiều lắm
    anh thương em rất nhiều
    anh rất vui khi gặp em
    anh muốn nói chuyện với em
    mình nói chuyện sau nhé
    em đừng suy nghĩ nhiều
    anh đang suy nghĩ về chuyện đó
    em nghỉ ngơi một chút đi
    anh không biết phải làm sao
    anh không muốn em buồn
    em cứ yên tâm nhé
    mọi chuyện sẽ ổn thôi
    cảm ơn em rất nhiều
    cảm ơn bạn đã giúp đỡ
    xin lỗi vì đã làm phiền
    chúng ta cùng cố gắng
    tôi muốn trao đổi về công việc
    tôi đang xử lý công việc
    tôi sẽ gửi thông tin sau
    tôi sẽ liên hệ lại
    xin vui lòng xác nhận
    xin vui lòng cung cấp thông tin
    vui lòng kiểm tra lại
    cần bổ sung thông tin
    cần giải quyết vấn đề
    cần đảm bảo chất lượng
    cần thực hiện đúng quy định
    cần dành thời gian kiểm tra
    cần nâng cao năng suất
    chúng tôi xin thông báo
    chúng tôi rất mong nhận được phản hồi
    chúng tôi sẽ hỗ trợ bạn
    tôi đã nhận được thông tin
    tôi sẽ sắp xếp thời gian
    tôi sẽ gửi tài liệu
    tôi sẽ hoàn thành công việc
    tôi muốn tìm hiểu thêm
    tôi đang học tiếng việt
    tôi đang sử dụng ứng dụng
    tôi cần sự giúp đỡ
    tôi rất vui được gặp bạn
    xin chào tất cả mọi người
    hẹn gặp lại vào ngày mai
    chúc mừng sinh nhật bạn
    chúc bạn thật nhiều sức khỏe
    chúc gia đình luôn hạnh phúc
    chúc mọi người thành công
    hãy chăm sóc bản thân
    hãy giữ gìn sức khỏe
    hãy cẩn thận khi đi đường
    hãy chia sẻ với bạn bè
    hãy tin tưởng vào bản thân
    hãy trân trọng những gì đang có
    thật lòng cảm ơn bạn
    đừng lo lắng quá nhiều
    đừng bỏ cuộc giữa chừng
    không có gì đâu
    không sao đâu em
    không cần phải lo lắng
    được rồi mình hiểu rồi
    mình sẽ cố gắng hơn
    mình dành thời gian cho nhau
    mình có thể nói chuyện không
    mình muốn đi ăn cơm
    mình đi uống cà phê nhé
    mình sẽ đến đúng giờ
    mình sẽ chờ bạn ở đây
    bạn có khỏe không
    bạn đang làm gì vậy
    bạn có thể giúp tôi không
    bạn muốn ăn gì hôm nay
    bạn có thể giải thích thêm
    bạn hãy kiểm tra chính tả
    vui lòng nhập chính xác
    vui lòng đọc kỹ hướng dẫn
    đọc sách mỗi ngày
    học tập và làm việc
    cải thiện chất lượng sản phẩm
    phát triển ứng dụng bàn phím
    nâng cấp hệ thống
    kiểm tra kết quả
    bảo vệ thông tin cá nhân
    quản lý thời gian hiệu quả
    tôn trọng ý kiến của người khác
    đề xuất phương án giải quyết
    sắp xếp công việc hợp lý
    sử dụng từ điển tiếng việt
    sửa lỗi chính tả
    phân tích ngữ cảnh
    dự đoán từ tiếp theo
    gõ tiếng việt có dấu
    gửi lời chúc tốt đẹp
    giữ lời hứa của mình
    chia sẻ những điều thú vị
    chăm sóc người thân
    lắng nghe và thấu hiểu
    nỗ lực mỗi ngày
    cố gắng không ngừng
    trải nghiệm thực tế
    kinh nghiệm làm việc
    trách nhiệm của mỗi người
    kết quả tốt đẹp
    một ngày bình yên
    một chút thời gian
    một người bạn tốt
    một công việc mới
    một cuộc sống tốt đẹp
    """.split(separator:"\n").map(String.init)
    static let contextualTypos:[String:String] = [
        "khôgn":"không",
        "thươgn":"thương",
        "đượcc":"được",
        "nhơss":"nhớ",
        "ngừoi":"người",
        "chuyệnn":"chuyện",
        "khôngg":"không",
        "thươnng":"thương",
        "ngườii":"người",
        "đưọc":"được",
        "đựoc":"được",
        "nhiềuu":"nhiều",
        "nhiêù":"nhiều",
        "muốnn":"muốn",
        "buồnn":"buồn",
        "đangg":"đang",
        "chưaa":"chưa",
        "cơmm":"cơm",
        "côgn":"công",
        "việcc":"việc",
        "thànnh":"thành",
        "tươgn":"tương",
        "mừgn":"mừng",
        "làmm":"làm",
        "nhớơ":"nhớ",
        "giốgn":"giống",
        "trườgn":"trường",
        "thườgn":"thường",
        "nóii":"nói",
        "biếtt":"biết",
        "hiểuu":"hiểu",
        "ságn":"sáng",
        "đúgn":"đúng",
        "vâỵ":"vậy",
        "thấyy":"thấy",
        "rồii":"rồi",
        "đẹpp":"đẹp",
        "ngàyy":"ngày",
        "lạii":"lại",
        "gặpp":"gặp",
        "cảmm":"cảm",
        "ơnn":"ơn",
        "lỗii":"lỗi",
        "chínnh":"chính",
        "tốtt":"tốt",
        "nhanhh":"nhanh",
        "chậmm":"chậm",
        "nhầmm":"nhầm",
        "thậtt":"thật",
        "quáa":"quá",
        "đờii":"đời",
        "sốgn":"sống",
        "cườii":"cười",
        "mệtt":"mệt",
        "khoẻe":"khoẻ",
        "khỏee":"khỏe",
        "hỏii":"hỏi",
        "trảa":"trả",
        "lờii":"lời",
        "đọcc":"đọc",
        "viếtt":"viết",
        "họcc":"học",
        "nhậpp":"nhập",
        "mậtt":"mật",
        "khẩuu":"khẩu",
        "thôgn":"thông",
        "tinn":"tin",
        "dữữ":"dữ",
        "liệuu":"liệu",
        "bạnn":"bạn",
        "anhh":"anh",
        "mìnnh":"mình",
        "tôii":"tôi"
    ]
    static let sentenceRechecks:[String:String] = [
        "có vẽ đang":"có vẻ đang",
        "có vẽ rất":"có vẻ rất",
        "có vẽ hơi":"có vẻ hơi",
        "có vẽ như":"có vẻ như",
        "có vẽ không ổn":"có vẻ không ổn",
        "sẽ cố gắn hơn":"sẽ cố gắng hơn",
        "cố gắn hết sức":"cố gắng hết sức",
        "giành thời gian":"dành thời gian",
        "dành chiến thắng":"giành chiến thắng",
        "có lẻ là":"có lẽ là",
        "có lẻ không":"có lẽ không",
        "không lẻ nào":"không lẽ nào",
        "nghĩ ngơi một":"nghỉ ngơi một",
        "cảm thấy bức súc":"cảm thấy bức xúc",
        "không thể chối cải":"không thể chối cãi",
        "đã sảy ra":"đã xảy ra",
        "sẽ sảy ra":"sẽ xảy ra",
        "cần phải sửa chửa":"cần phải sửa chữa",
        "rất đáng trân trộng":"rất đáng trân trọng",
        "điều đó có nghỉa":"điều đó có nghĩa",
        "có ý nghỉa":"có ý nghĩa",
        "tôi đã sẵng sàng":"tôi đã sẵn sàng",
        "hết sức cẩn thẩn":"hết sức cẩn thận"
    ]
    static let modelVocabulary:Set<String> = Set((modelCorpus+phrases).flatMap { $0.split(separator:" ").map(String.init) })
    static let modelIndex:[String:[String:Int]] = {
        var result:[String:[String:Int]]=[:]
        for phrase in Set(modelCorpus+phrases) {
            let words=phrase.split(separator:" ").map(String.init)
            guard words.count>=2 else{continue}
            for i in 1..<words.count {
                for length in 1...min(4,i) {
                    let key=words[(i-length)..<i].joined(separator:" ")
                    for count in 1...min(5,words.count-i) {
                        let continuation=words[i..<(i+count)].joined(separator:" ")
                        result[key,default:[:]][continuation,default:0]+=1
                    }
                }
            }
        }
        return result
    }()
    static func completions(context:[String],partial:String="",limit:Int=3)->[String] {
        let prior=Array(context.suffix(4)).map{$0.lowercased()}
        guard !prior.isEmpty,limit>0 else{return []}
        var scored:[String:Int]=[:]
        for n in 1...prior.count {
            for (value,count) in modelIndex[prior.suffix(n).joined(separator:" ")] ?? [:] {
                let first=String(value.split(separator:" ").first ?? "")
                guard partial.isEmpty || first.hasPrefix(partial.lowercased()),value != partial.lowercased() else{continue}
                let score=n*1000+min(count,30)*30+min(5,value.split(separator:" ").count)*12
                scored[value]=max(scored[value] ?? 0,score)
            }
        }
        return scored.sorted{$0.value==$1.value ? $0.key<$1.key : $0.value>$1.value}.prefix(min(8,limit)).map(\.key)
    }
    static func nearKey(_ a:Character,_ b:Character)->Bool {
        let rows=["qwertyuiop","asdfghjkl","zxcvbnm"]
        let x=TypingProText.fold(String(a)),y=TypingProText.fold(String(b))
        guard x.count==1,y.count==1,x != y else{return false}
        var p:(Double,Int)?,q:(Double,Int)?
        for (r,row) in rows.enumerated() {
            for (i,ch) in row.enumerated() {
                if String(ch)==x {p=(Double(i)+Double(r)*0.35,r)}
                if String(ch)==y {q=(Double(i)+Double(r)*0.35,r)}
            }
        }
        guard let p,let q else{return false}
        return abs(p.0-q.0)<=1.1 && abs(p.1-q.1)<=1
    }
    // A single adjacent-key substitution, repeated/missing character, or
    // transposition. No general fuzzy rewrite of valid words or names.
    static func learnedKeyWeight(_ source:String,_ target:String,feedback:TypingProFeedback)->Int {
        let a=Array(source),b=Array(target)
        guard a.count==b.count else{return 0}
        let differences=a.indices.filter{a[$0] != b[$0]}
        guard differences.count==1,let index=differences.first,nearKey(a[index],b[index]) else{return 0}
        let from=TypingProText.fold(String(a[index])),to=TypingProText.fold(String(b[index]))
        var evidence=0
        for pair in feedback.pairs where pair.accepted>=2 && pair.accepted>pair.rejected {
            let p=Array(pair.source),q=Array(pair.target)
            guard p.count==q.count else{continue}
            let changes=p.indices.filter{p[$0] != q[$0]}
            if changes.count==1,let i=changes.first,
               TypingProText.fold(String(p[i]))==from,TypingProText.fold(String(q[i]))==to {
                evidence+=min(5,pair.accepted-pair.rejected)
            }
        }
        // Never turn weak context into an automatic correction using this
        // small personal prior alone.
        return min(8,evidence)
    }
    static func singleTypingError(_ source:String,_ target:String)->Bool {
        let a=Array(source),b=Array(target)
        guard (3...24).contains(a.count),(2...24).contains(b.count),a != b else{return false}
        if a.count==b.count {
            let mismatches=a.indices.filter{a[$0] != b[$0]}
            if mismatches.count==1,let i=mismatches.first{return nearKey(a[i],b[i])}
            if mismatches.count==2 {
                let i=mismatches[0],j=mismatches[1]
                return j==i+1 && TypingProText.fold(String(a[i]))==TypingProText.fold(String(b[j])) && TypingProText.fold(String(a[j]))==TypingProText.fold(String(b[i]))
            }
            return false
        }
        guard abs(a.count-b.count)==1 else{return false}
        let longer=a.count>b.count ? a:b,shorter=a.count>b.count ? b:a
        return longer.indices.contains { index in
            var candidate=longer;candidate.remove(at:index);return candidate==shorter
        }
    }
    static func sentenceRecovery(words:[String],settings:VietnameseAutoCorrectSettings,protected:Set<String>=[],feedback:TypingProFeedback=TypingProFeedback())->(original:String,corrected:String,count:Int)? {
        guard ["careful","advanced"].contains(settings.mode),words.count>=3 else{return nil}
        for count in stride(from:min(5,words.count),through:3,by:-1) {
            let input=Array(words.suffix(count))
            guard input.allSatisfy({$0.allSatisfy(\.isLetter)}),
                  !input.dropFirst().contains(where:{$0.first?.isUppercase==true}),
                  let replacement=sentenceRechecks[input.map{$0.lowercased()}.joined(separator:" ")] else{continue}
            let parts=replacement.split(separator:" ").map(String.init)
            guard parts.count==input.count else{continue}
            let safe=zip(input,parts).allSatisfy{pair in
                pair.0.lowercased()==pair.1 || (!protected.contains(pair.0.lowercased()) && !feedback.rejects(pair.0,pair.1))
            }
            guard safe else{continue}
            let target=zip(input,parts).map{preserveCase($0.1,source:$0.0)}.joined(separator:" ")
            return (input.joined(separator:" "),target,count)
        }
        return nil
    }
    static let fixed:[String:String]=["giử":"giữ","sữ":"sửa","xắp":"sắp","chuyễn":"chuyển","nhiểu":"nhiều","ngĩ":"nghĩ","iêu":"yêu","buồngg":"buồn"]
    static let phrases=TypingProText.examples+[
        "em ăn gì chưa nè","em ăn cơm chưa","em ăn gì chưa","em ăn","anh ăn cơm chưa","em chưa ăn cơm",
        "anh đang suy nghĩ","đang suy nghĩ","suy nghĩ","anh rất thương yêu em","thương yêu","anh sẽ luôn bên em",
        "em đừng buồn nữa","đừng buồn","buồn nữa","không dấu","gõ không dấu","tiếng việt có dấu","tự thêm dấu",
        "em đang làm gì","anh đang làm gì vậy","anh đang làm việc","em đang đi đâu","em ở đâu","em có khỏe không",
        "anh nhớ em","anh nhớ em nhiều lắm","em nhớ anh","anh yêu em nhiều","chúc em ngủ ngon",
        "anh về tới nhà rồi","em về nhà chưa","anh về nhà rồi","hôm nay em thế nào","hôm nay trời đẹp",
        "cảm ơn em","cảm ơn anh","cảm ơn bạn","xin chào bạn","xin lỗi em","không có gì","không sao đâu",
        "anh không biết","em không biết","tôi không biết","đi làm về","đi chơi không","đi ăn cơm",
        "đang ăn cơm","ăn cơm","ăn gì","gì chưa","chưa nè","gì vậy","gì đó","ngủ ngon","ngày mai",
        "rất nhiều","nhiều lắm","rất vui","rất thương","rất yêu","sẽ luôn","sẽ không","sẽ đi","sẽ đến",
        "anh sẽ","em sẽ","tôi sẽ","mình sẽ","bạn sẽ","anh đang","em đang","tôi đang","mình đang",
        "đừng lo","đừng khóc","đừng buồn","về nhà","ở nhà","tại sao","như thế nào","như vậy","thế nào",
        "bây giờ","bao giờ","bao nhiêu","có phải","có thể","có muốn","có gì","chưa biết","chưa ngủ",
        "một ngày","một chút","một mình","mọi người","người yêu","người bạn","bạn bè","gia đình",
        "công việc","làm việc","đi học","học tiếng việt","tiếng việt","tôi muốn","mình muốn","em muốn",
        "được không","đúng rồi","đúng không","thật không","thật lòng","thật sự","cố gắng","cẩn thận",
        "tốt lành","bình yên","hạnh phúc","sức khỏe","chúc mừng","sinh nhật","gặp lại","hẹn gặp",
        "hôm qua","ngày hôm nay","sáng nay","tối nay","chiều nay","buổi sáng","buổi tối","buổi chiều"
    ]
    struct Rule {let prefix:[String];let source:String;let target:String}
    static let rules:[String:[Rule]] = {
        var map:[String:[Rule]]=[:]
        for phrase in phrases {
            let words=phrase.split(separator:" ").map(String.init)
            for i in 1..<words.count {
                let source=TypingProText.fold(words[i])
                let prefix=Array(words[..<i].suffix(4))
                map[source,default:[]].append(Rule(prefix:prefix,source:source,target:words[i]))
            }
        }
        // Correct actual misspellings only in known contexts.
        for (prefix,source,target) in [("suy","nghỉ","nghĩ"),("ăn","cơn","cơm"),("thương","iêu","yêu"),("anh","sẻ","sẽ"),("em","sẻ","sẽ"),("tôi","sẻ","sẽ"),("đừng","buồng","buồn")] {
            map[source,default:[]].append(Rule(prefix:[prefix],source:source,target:target))
        }
        return map
    }()
    static func context(_ before:String)->[String] {
        PersonalPhraseModel.context(before).suffix(4).map{$0.lowercased()}
    }
    static func preserveCase(_ target:String,source:String)->String {
        if source.count>1 && source==source.uppercased(){return target.uppercased()}
        if source.first?.isUppercase==true{return target.prefix(1).uppercased()+target.dropFirst()}
        return target
    }
    static func choices(word:String,context prior:[String],settings:VietnameseAutoCorrectSettings,explicitVietnamese:Bool,english:Set<String>,known:Set<String>,protected:Set<String>=[],feedback:TypingProFeedback=TypingProFeedback(),learned:PersonalPhraseModel?=nil,includeTypos:Bool=false,accentBuckets:[String:[String]]=[:],following:[String]=[])->[Choice] {
        guard settings.mode != "off",(2...24).contains(word.count),word.allSatisfy(\.isLetter),
              word != word.uppercased() || word.count<2 else{return []}
        let w=word.lowercased(), ascii=w.allSatisfy(\.isASCII)
        guard !protected.contains(w) else{return []}
        let preceding=Array(prior.suffix(4)).map{$0.lowercased()}
        let viContext=explicitVietnamese || preceding.contains{!$0.allSatisfy(\.isASCII) || ["anh","em","minh","toi","ban","hom","ngay","xin"].contains($0)}
        var ranked:[String:Int]=[:]
        if let prefix=preceding.last,word.first?.isUppercase != true,
           let target=contextualSpelling[w]?[prefix],
           !(w=="giám" && following.first.map({giamContinuations.contains($0.lowercased())})==true) {
            // An exact curated contextual correction outranks generic typos
            // and learned priors; otherwise two valid accent styles can tie.
            ranked[target]=160
        }
        let matched=(rules[w] ?? []).filter{rule in
            guard preceding.count>=rule.prefix.count else{return false}
            let actual=Array(preceding.suffix(rule.prefix.count))
            return actual==rule.prefix || (ascii && actual.map(TypingProText.fold)==rule.prefix.map(TypingProText.fold))
        }
        for rule in matched where rule.target != w && (!ascii || settings.restoreAccents) {
            ranked[rule.target]=max(ranked[rule.target] ?? 0,90+rule.prefix.count*10)
        }
        if !ascii,let target=fixed[w]{ranked[target]=max(ranked[target] ?? 0,100)}
        if ascii,settings.restoreAccents,let target=frequent[w],target != w {
            let score=strong.contains(w) && !english.contains(w) ? 94 : viContext && settings.mode=="advanced" && !english.contains(w) ? 92 : 45
            ranked[target]=max(ranked[target] ?? 0,score)
        }
        if ascii,settings.restoreAccents,viContext,!english.contains(w) {
            let variants=(accentBuckets[w] ?? []).filter{$0 != w}
            // Dictionary-only evidence is never enough in careful mode.
            // Even in advanced mode, require explicit Vietnamese and a single
            // unambiguous dictionary match, not a valid unaccented word.
            for candidate in variants.prefix(8) {
                let score=explicitVietnamese && settings.mode=="advanced" && variants.count==1 && !known.contains(w) ? 90 : 35
                ranked[candidate]=max(ranked[candidate] ?? 0,score)
            }
        }
        if viContext || !english.contains(w) {
            for target in feedback.preferred(w,minimum:3) where !target.contains(" ") && (!ascii || settings.restoreAccents) {
                ranked[target]=max(ranked[target] ?? 0,105)
            }
        }
        if ascii,settings.restoreAccents,viContext,let learned,!preceding.isEmpty {
            // Exact previous context, then accent-insensitive match of the
            // next word. No learned rewrite from a single observation.
            let day=PersonalPhraseModel.day()
            let prefixes=(1...preceding.count).map{preceding.suffix($0).joined(separator:" ")}
            for (phrase,entry) in learned.entries where entry.count>=3 && entry.day<=day && (entry.pinned==true || entry.day>=day-90) {
                guard let split=phrase.lastIndex(of:" ") else{continue}
                let leading=phrase[..<split]
                let prefix=prefixes.last(where:{leading==$0 || ($0==prefixes.last && leading.hasSuffix(" "+$0))})
                guard let prefix else{continue}
                let target=String(phrase[phrase.index(after:split)...])
                guard target != w,TypingProText.fold(target)==w else{continue}
                let length=prefix.split(separator:" ").count
                ranked[target]=max(ranked[target] ?? 0,92+min(15,entry.count)+length*5)
            }
        }
        if includeTypos {
            for target in EverydayLanguage.spell(w,known:known) {ranked[target]=max(ranked[target] ?? 0,40)}
            if !known.contains(w),!english.contains(w),w.count>=3,viContext {
                for target in typoVariants(w,known:known) {ranked[target]=max(ranked[target] ?? 0,30)}
            }
        }
        // Avoid guessing from dictionary distance alone. A curated typo
        // may auto-correct; a novel typo needs a strong local n-gram match.
        let protectedForm=word.first?.isUppercase==true || english.contains(w) || known.contains(w) || modelVocabulary.contains(w) ||
            EverydayLanguage.regionWords.values.contains(where:{$0.contains(w)}) || EverydayLanguage.abbreviations[w] != nil
        if !protectedForm && (viContext || !ascii) {
            if let target=contextualTypos[w] {ranked[target]=max(ranked[target] ?? 0,125)}
            if settings.restoreAccents || !ascii {
                var evidence:[String:Int]=[:]
                for n in 1...max(1,min(4,preceding.count)) where n<=preceding.count {
                    let key=preceding.suffix(n).joined(separator:" ")
                    for (candidate,count) in modelIndex[key] ?? [:] where !candidate.contains(" ") && singleTypingError(w,candidate) {
                        evidence[candidate]=max(evidence[candidate] ?? 0,n*12+min(8,count)*4)
                    }
                }
                for (candidate,score) in evidence {
                    let confidence=score>=36 ? 100+min(15,score/4)+learnedKeyWeight(w,candidate,feedback:feedback) : 55
                    ranked[candidate]=max(ranked[candidate] ?? 0,confidence)
                }
            }
        }
        let sorted=ranked.filter{!feedback.rejects(w,$0.key) && $0.key != w}
            .sorted{$0.value==$1.value ? $0.key<$1.key : $0.value>$1.value}
        return Array(sorted.prefix(3).enumerated().map{index,item in
            let clear=sorted.count==1 || item.value-sorted[1].value>=10
            let safeLanguage=explicitVietnamese || !english.contains(w) || (viContext && item.value>=100)
            let automatic=index==0 && clear && safeLanguage && item.value>=90 && ["careful","advanced"].contains(settings.mode)
            return Choice(text:preserveCase(item.key,source:word),automatic:automatic)
        })
    }
    static func typoVariants(_ word:String,known:Set<String>)->[String] {
        let chars=Array(word);guard (3...24).contains(chars.count) else{return []}
        let rows=["qwertyuiop","asdfghjkl","zxcvbnm"]
        let positions=Dictionary(uniqueKeysWithValues:rows.enumerated().flatMap{r,row in row.enumerated().map{(ch:$0.element,x:Double($0.offset)+Double(r)*0.3,y:r)}}.map{($0.ch,($0.x,$0.y))})
        var options=Set<String>()
        func add(_ value:[Character]){let s=String(value);if s != word,known.contains(s){options.insert(s)}}
        for i in chars.indices {
            var deleted=chars;deleted.remove(at:i);add(deleted)
            if i+1<chars.count {var swapped=chars;swapped.swapAt(i,i+1);add(swapped)}
            if let here=positions[chars[i]] {
                for (ch,pos) in positions where abs(here.0-pos.0)<=1.1 && abs(here.1-pos.1)<=1 {
                    var variant=chars;variant[i]=ch;add(variant)
                }
            }
        }
        for i in 0...chars.count {for ch in "abcdefghijklmnopqrstuvwxyz"{var variant=chars;variant.insert(ch,at:i);add(variant)}}
        return Array(options.sorted().prefix(3))
    }
}
