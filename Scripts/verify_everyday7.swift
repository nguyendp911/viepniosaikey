import Foundation
import CryptoKit

@main struct VerifyEveryday7 {
    static func main() throws {
        let legacy=Data(#"{"entries":{"em ăn gì":{"count":2,"day":100}}}"#.utf8)
        var model=try JSONDecoder().decode(PersonalPhraseModel.self,from:legacy)
        precondition(model.suggestions(context:["em","ăn"],day:100).first=="gì")
        precondition(model.setPinned("em ăn gì",true))
        model.prune(day:250)
        precondition(model.suggestions(context:["em","ăn"],day:250).first=="gì")
        precondition(model.edit("em ăn gì",to:"em ăn gì chưa nè",day:250))
        precondition(model.entries["em ăn gì"]==nil && model.entries["em ăn gì chưa nè"]?.pinned==true)
        precondition(!model.edit(nil,to:"mật khẩu bí mật",day:250))
        precondition(!model.edit(nil,to:"em ăn gì chưa nè",day:250))
        var incoming=PersonalPhraseModel()
        incoming.observe(["em","ăn","gì","chưa","nè"],day:250)
        incoming.observe(["em","ăn","gì","chưa","nè"],day:250)
        model.merge(incoming,day:250)
        precondition(model.entries["em ăn gì chưa nè"]?.count==2 && model.entries["em ăn gì chưa nè"]?.pinned==true)
        let copy=try JSONDecoder().decode(PersonalPhraseModel.self,from:JSONEncoder().encode(model))
        precondition(copy.entries["em ăn gì chưa nè"]?.pinned==true)
        model.remove("em ăn gì chưa nè")
        precondition(model.entries["em ăn gì chưa nè"]==nil)
        let known:Set<String>=["sửa","sữa","giữ","chuyển","nghĩ","nghỉ","nhiều","khỏe","sắp"]
        precondition(EverydayLanguage.spell("sữ",known:known)==["sửa"])
        precondition(EverydayLanguage.spell("giử",known:known)==["giữ"])
        precondition(EverydayLanguage.spell("muôn",known:["muông"]).contains("muông"))
        precondition(EverydayLanguage.accent("hoà",style:"traditional")=="hòa")
        precondition(EverydayLanguage.accent("Thủy",style:"modern")=="Thuỷ")
        precondition(EverydayLanguage.accent("quý",style:"traditional")=="quý")
        precondition(EverydayLanguage.accent("hoà",style:"existing")=="hoà")
        var prefs=EverydayPreferences();prefs.abbreviations=true;prefs.regional="south";prefs.rowSpacing=[0,100,6,7]
        precondition(EverydayLanguage.candidates(word:"ko",preferences:prefs,known:known).contains("không"))
        precondition(EverydayLanguage.candidates(word:"tu",preferences:prefs,known:known).contains("tui"))
        precondition(prefs.normalized.rowSpacing==[3,9,6,7])
        var map=EverydayTouchMap();map.record(x:1,y:1);map.record(x:0,y:0);map.record(x:-1,y:0)
        precondition(map.bins[0]==1 && map.bins[49]==1 && map.bins.reduce(0,+)==2)
        let key=EverydayEncryption.key(EverydayEncryption.makeKey())!
        let plaintext=try JSONEncoder().encode(copy)
        let ciphertext=try EverydayEncryption.seal(plaintext,using:key)
        precondition(ciphertext != plaintext)
        let opened=try EverydayEncryption.open(ciphertext,using:key)
        precondition(opened==plaintext)
        precondition((try? EverydayEncryption.open(ciphertext,using:SymmetricKey(size:.bits256)))==nil)
        var tampered=ciphertext;tampered[tampered.startIndex] ^= 1
        precondition((try? EverydayEncryption.open(tampered,using:key))==nil)
        var feedback=TypingProFeedback();feedback.record(source:"sữ",target:"sửa",accept:true)
        var other=feedback;other.record(source:"sữ",target:"sửa",accept:true)
        feedback.mergeBackup(other)
        precondition(feedback.preferred("sữ",minimum:2)==["sửa"])
        do {
        let config=VietnameseAutoCorrectSettings()
        let english:Set<String>=["an","on","too","can","the","you","hello"]
        let known:Set<String>=["ăn","gì","chưa","nè","cơm","nghĩ","giữ","không","dấu","store"]
        func correction(_ word:String,_ previous:String)->String? {
            VietnameseAutoCorrect.choices(word:word,context:VietnameseAutoCorrect.context(previous),settings:config,explicitVietnamese:false,english:english,known:known).first(where:{$0.automatic})?.text
        }
        precondition(correction("an","em ")=="ăn")
        precondition(correction("gi","em ăn ")=="gì")
        precondition(correction("chua","em ăn gì ")=="chưa")
        precondition(correction("ne","em ăn gì chưa ")=="nè")
        precondition(correction("khong","")=="không")
        precondition(correction("dau","không ")=="dấu")
        precondition(correction("nghỉ","anh đang suy ")=="nghĩ")
        precondition(correction("cơn","em ăn ")=="cơm")
        precondition(correction("giử","")=="giữ")
        // Test every curated contextual correction through the actual ranking API.
        for (source,contexts) in VietnameseAutoCorrect.contextualSpelling {
            for (prefix,target) in contexts {
                precondition(correction(source,prefix+" ")==target,"Context: "+prefix+" "+source)
            }
        }
        for (source,target) in VietnameseAutoCorrect.contextualPairs {
            let pair=source.split(separator:" ").map(String.init)
            precondition(VietnameseAutoCorrect.contextualPairRecovery(previous:pair[0],current:pair[1],settings:config)==target,source)
        }
        precondition(correction("giám","không ")=="dám")
        precondition(correction("giám","giám đốc ")==nil)
        precondition(correction("giám","") == nil)
        precondition(correction("giám","không. ")==nil)
        precondition(correction("giám","Không ")=="dám")
        precondition(correction("sẽ","anh ")==nil)
        precondition(correction("xúc","cảm ")==nil)
        precondition(correction("gắn","cố ")==nil) // "cố gắn" can mean trying to attach something.
        precondition(VietnameseAutoCorrect.continuationRecovery(original:"giám",corrected:"dám",current:"quản",settings:config)==nil)
        precondition(VietnameseAutoCorrect.choices(word:"giám",context:["không"],settings:config,explicitVietnamese:true,english:[],known:known,following:["sát"]).allSatisfy{!$0.automatic})
        precondition(VietnameseAutoCorrect.continuationRecovery(original:"giám",corrected:"dám",current:"sát",settings:config)=="giám sát")
        precondition(VietnameseAutoCorrect.continuationRecovery(original:"giám",corrected:"dám",current:"nói",settings:config)==nil)
        precondition(VietnameseAutoCorrect.continuationRecovery(original:"dám",corrected:"dám",current:"sát",settings:config)==nil)
        precondition(VietnameseAutoCorrect.contextualPairRecovery(previous:"Trân",current:"thành",settings:config)=="Chân thành")
        precondition(VietnameseAutoCorrect.contextualPairRecovery(previous:"giám",current:"sát",settings:config)==nil)
        precondition(VietnameseAutoCorrect.contextualPairRecovery(previous:"sử",current:"dụng",settings:config)==nil)
        var rejected=TypingProFeedback();rejected.record(source:"giám",target:"dám",accept:false)
        precondition(VietnameseAutoCorrect.choices(word:"giám",context:["không"],settings:config,explicitVietnamese:true,english:[],known:known,feedback:rejected).allSatisfy{!$0.automatic})
        precondition(VietnameseAutoCorrect.choices(word:"giám",context:["không"],settings:config,explicitVietnamese:true,english:[],known:known,protected:["giám"]).isEmpty)
        var suggestOnly=config;suggestOnly.mode="suggest"
        precondition(VietnameseAutoCorrect.choices(word:"giám",context:["không"],settings:suggestOnly,explicitVietnamese:true,english:[],known:known).first?.text=="dám")
        precondition(VietnameseAutoCorrect.choices(word:"giám",context:["không"],settings:suggestOnly,explicitVietnamese:true,english:[],known:known).allSatisfy{!$0.automatic})
        precondition(VietnameseAutoCorrect.contextualPairRecovery(previous:"sử",current:"lý",settings:suggestOnly)==nil)
        var noRestore=config;noRestore.restoreAccents=false
        precondition(VietnameseAutoCorrect.choices(word:"giám",context:["không"],settings:noRestore,explicitVietnamese:true,english:[],known:known).first?.automatic==true)
        var disabled=config;disabled.mode="off"
        precondition(VietnameseAutoCorrect.choices(word:"giám",context:["không"],settings:disabled,explicitVietnamese:true,english:[],known:known).isEmpty)
        let vi=VietnameseAutoCorrect.self
        for (source,target) in vi.contextualTypos {
            precondition(vi.choices(word:source,context:["em"],settings:config,explicitVietnamese:true,english:[],known:[],protected:[]).first(where:{$0.automatic})?.text==target,source)
        }
        for (source,target) in vi.sentenceRechecks where source.split(separator:" ").count>=3 {
            let words=source.split(separator:" ").map(String.init)
            precondition(vi.sentenceRecovery(words:words,settings:config)?.corrected==target,source)
        }
        precondition(vi.sentenceRecovery(words:["anh","có","vẽ","đang"],settings:config)?.corrected=="có vẻ đang")
        precondition(vi.sentenceRecovery(words:["anh","có","vẽ","tranh"],settings:config)==nil)
        precondition(vi.sentenceRecovery(words:["cố","gắn","cái","này"],settings:config)==nil)
        precondition(vi.sentenceRecovery(words:["có","vẽ","đang"],settings:config,protected:["vẽ"])==nil)
        precondition(vi.sentenceRecovery(words:["có","vẽ","đang"],settings:suggestOnly)==nil)
        precondition(vi.singleTypingError("khôgn","không"))
        precondition(vi.singleTypingError("đượcc","được"))
        precondition(vi.nearKey("g","h"))
        precondition(!vi.nearKey("q","m"))
        var keyFeedback=TypingProFeedback()
        keyFeedback.record(source:"gan",target:"han",accept:true)
        keyFeedback.record(source:"gan",target:"han",accept:true)
        precondition(vi.learnedKeyWeight("gọc","học",feedback:keyFeedback)>0)
        precondition(vi.learnedKeyWeight("gọc","học",feedback:TypingProFeedback())==0)
        precondition(vi.completions(context:["em","ăn"],limit:8).contains("gì chưa nè"))
        precondition(vi.completions(context:["em","ăn"],partial:"gì",limit:8).contains("gì chưa nè"))
        precondition(vi.completions(context:["em","ăn"],partial:"xyz").isEmpty)
        precondition(vi.choices(word:"Khôgn",context:["em"],settings:config,explicitVietnamese:true,english:[],known:[]).allSatisfy{!$0.automatic})
        precondition(vi.choices(word:"khôgn",context:["em"],settings:config,explicitVietnamese:true,english:[],known:["khôgn"]).allSatisfy{!$0.automatic})
        print("PASS Vietnamese Intelligence 2.0: contextual spelling, bounded n-grams, typo detection, sentence recheck and protection")
        precondition(correction("an","I have ")==nil && correction("on","turn it ")==nil)
        precondition(correction("ban","")==nil)
        precondition(VietnameseAutoCorrect.pairRecovery(previous:"hom",current:"nay",settings:config)=="hôm nay")
        precondition(VietnameseAutoCorrect.pairRecovery(previous:"Cam",current:"on",settings:config)=="Cảm ơn")
        precondition(VietnameseAutoCorrect.pairRecovery(previous:"hom",current:"nay",settings:config,protected:["hom"])==nil)
        var personal=PersonalPhraseModel()
        for _ in 0..<3{personal.observe(["em","ăn","mì"],day:PersonalPhraseModel.day())}
        precondition(VietnameseAutoCorrect.choices(word:"mi",context:["em","ăn"],settings:config,explicitVietnamese:false,english:english,known:known,learned:personal).first(where:{$0.automatic})?.text=="mì")
        var noAccent=config;noAccent.restoreAccents=false
        precondition(VietnameseAutoCorrect.choices(word:"an",context:["em"],settings:noAccent,explicitVietnamese:true,english:english,known:known).isEmpty)
        precondition(VietnameseAutoCorrect.choices(word:"giử",context:[],settings:config,explicitVietnamese:true,english:english,known:known,protected:["giử"]).isEmpty)
        precondition(VietnameseAutoCorrect.typoVariants("stroe",known:known).contains("store"))
        print("PASS Vietnamese AutoCorrect: contextual accent restoration, spelling, English protection, dictionary and typo variants")
        }
        var foldedModel=PersonalPhraseModel()
        for _ in 0..<3{foldedModel.observe(["em","ăn","cơm","chưa"])}
        precondition(foldedModel.suggestions(context:["em","ăn"],partial:"com",accentFallback:true).contains("cơm chưa"))
        precondition(foldedModel.suggestions(context:["em","ăn"],partial:"com").isEmpty)
        precondition(ToolStudioCatalog.matches("Bật/tắt Couple",query:"couple lanh"))
        precondition(ToolStudioCatalog.matches("Dịch",query:"dich"))
        precondition(Set(ToolStudioCatalog.names).count==ToolStudioCatalog.names.count)
        let core = ToolStudioCatalog.coreGroups.flatMap { $0.2 }
        precondition(ToolStudioCatalog.coreGroups.count == 8)
        precondition(Set(core).count == core.count)
        precondition(Set(core + ToolStudioCatalog.advancedNames) == Set(ToolStudioCatalog.names))
        precondition(Set(core).isDisjoint(with:ToolStudioCatalog.advancedNames))
        var tools=ToolStudioPreferences();tools.workspace="work";tools.pins["work"]=["Máy tính","Máy tính","unknown"]
        precondition(tools.normalized.favorites==["Máy tính"])
        precondition(tools.normalized.quick(hasSelection:true,hasDraft:true).first=="Smart Text Editor")
        precondition(ToolTextTransform.unaccent.apply("Đặng Thị Ánh")=="Dang Thi Anh")
        precondition(ToolTextTransform.unique.apply("a\nb\na")=="a\nb")
        precondition(ToolTextTransform.numbered.apply("a\n\nb")=="1. a\n2. b")
        var advanced=VietnameseAutoCorrectSettings();advanced.mode="advanced"
        let uniqueAccent=VietnameseAutoCorrect.choices(word:"tuyet",context:[],settings:advanced,explicitVietnamese:true,english:[],known:["tuyệt"],accentBuckets:["tuyet":["tuyệt"]])
        precondition(uniqueAccent.first?.text=="tuyệt" && uniqueAccent.first?.automatic==true)
        let ambiguousAccent=VietnameseAutoCorrect.choices(word:"tuyet",context:[],settings:advanced,explicitVietnamese:true,english:[],known:["tuyệt","tuyết"],accentBuckets:["tuyet":["tuyết","tuyệt"]])
        precondition(ambiguousAccent.count==2 && ambiguousAccent.allSatisfy{!$0.automatic})
        print("PASS Tool Studio: search, workspaces, bounded text transforms and learned accent fallback")
        let start=Date()
        for _ in 0..<10000{_ = EverydayLanguage.spell("giử",known:known)}
        print("PASS Everyday 7: migration, pinned persistence, edits, merge, region, spelling, tone, heatmap and authenticated encryption")
        print("Everyday spell fixture mean ms:",Date().timeIntervalSince(start)*1000/10000)
    }
}
