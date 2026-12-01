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
            ("cố","gắn","gắng"),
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
    static let giamContinuations:Set<String> = ["sát","định","hộ","thị","khảo","đốc","quản","chế"]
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
            ranked[target]=130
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
