import UIKit

struct AutoPreviousWord {
    let document:UUID
    let prefix:String
    let word:String
    let after:String
    var originalBeforeCorrection:String?=nil
    // Only words typed and committed in this session; bounded to four.
    var history:[String]=[]
    var historyPrefix:String=""
}
struct AutoCorrectionUndo {
    let document:UUID
    let prefix:String
    let original:String
    let corrected:String
    let after:String
    var boundary=""
    var expectedBefore:String?
}
extension KeyboardViewController {
    func resetAutoWord(){autoWordDocument=nil;autoWordPrefix=nil;autoWordExpected=nil;autoWordAfter=nil}
    var canVietnameseCorrect:Bool {
        vietnameseAutoCorrect.mode != "off" && offlineConfig.layout.latin && !KeyboardSettings.privateTypingMode &&
        (!useSmartBilingual || (bilingualPreference != .english && pro6Language != .english)) && !proPrivate &&
        fieldPolicy.allowsAutoCorrection
    }
    func beginAutoWord(_ key:String) {
        guard canVietnameseCorrect,key.count==1 else{resetAutoWord();return}
        let proxy=textDocumentProxy
        // VNI modifier digits continue an already verified owned syllable.
        if typingMode=="vni",key.first?.isNumber==true,
           autoWordDocument==proxy.documentIdentifier,autoWordExpected==proxy.documentContextBeforeInput,
           autoWordAfter==(proxy.documentContextAfterInput ?? ""), (proxy.selectedText?.isEmpty ?? true) {return}
        guard key.first?.isLetter==true else{resetAutoWord();return}
        let before=proxy.documentContextBeforeInput ?? "",after=proxy.documentContextAfterInput ?? ""
        guard (proxy.selectedText?.isEmpty ?? true),after.first?.isLetter != true,after.first?.isNumber != true else{resetAutoWord();return}
        if autoWordDocument==proxy.documentIdentifier,autoWordExpected==before,autoWordAfter==after{return}
        resetAutoWord()
        guard before.last.map({$0.isWhitespace || ".!?,".contains($0)}) ?? true else{return}
        autoWordDocument=proxy.documentIdentifier;autoWordPrefix=String(before.suffix(40));autoWordAfter=after
    }
    func finishAutoWord() {
        let proxy=textDocumentProxy
        guard let prefix=autoWordPrefix,autoWordDocument==proxy.documentIdentifier,let before=proxy.documentContextBeforeInput,
              autoWordAfter==(proxy.documentContextAfterInput ?? ""), (proxy.selectedText?.isEmpty ?? true) else{resetAutoWord();return}
        let word=String(before.reversed().prefix(while:{$0.isLetter}).reversed())
        guard !word.isEmpty,word.count<=24,before.hasSuffix(prefix+word) else{resetAutoWord();return}
        autoWordExpected=before
    }
    func learnAcceptedVietnameseCorrection() {
        guard let edit=autoCorrectionUndo,
              textDocumentProxy.documentIdentifier==edit.document,
              textDocumentProxy.documentContextBeforeInput==edit.expectedBefore,
              (textDocumentProxy.documentContextAfterInput ?? "")==edit.after,
              (textDocumentProxy.selectedText?.isEmpty ?? true),
              learnWordsEnabled,!proPrivate,!KeyboardSettings.privateTypingMode else{return}
        let original=edit.original.split(separator:" ").map(String.init)
        let corrected=edit.corrected.split(separator:" ").map(String.init)
        guard original.count==corrected.count else{return}
        for (source,target) in zip(original,corrected) where source != target &&
            !SmartTyping.vietnameseSet.contains(source.lowercased()) && !SmartTyping.englishSet.contains(source.lowercased()) {
            recordPro6Feedback(source:source,target:target,accepted:true)
        }
    }
    func applyVietnameseCorrection(boundary:String)->AutoCorrectionUndo? {
        defer{resetAutoWord()}
        let previousOwned=autoPreviousWord
        autoPreviousWord=nil
        guard canVietnameseCorrect,[" ","\n",".",",","!","?",";",":"].contains(boundary),
              let prefix=autoWordPrefix,let before=textDocumentProxy.documentContextBeforeInput,
              autoWordExpected==before,autoWordDocument==textDocumentProxy.documentIdentifier,
              autoWordAfter==(textDocumentProxy.documentContextAfterInput ?? ""),
              (textDocumentProxy.selectedText?.isEmpty ?? true) else{return nil}
        let word=String(before.reversed().prefix(while:{$0.isLetter}).reversed())
        guard !word.isEmpty,before.hasSuffix(prefix+word),
              cachedReplacements[word.lowercased()]==nil,cachedSnippets[word]==nil,
              OfflineProStore.expansion(token:word,profile:offlineConfig.profile,items:offlineSnippets)==nil else{return nil}
        let previous=String(before.dropLast(word.count))
        // Protect URL/email/technical tokens and user-authored dictionary entries.
        let token=before.split(whereSeparator:{$0.isWhitespace}).last ?? ""
        guard token.allSatisfy(\.isLetter) else{return nil}
        let feedback=learnWordsEnabled && !proPrivate && pro6FeedbackRevision==TypingProFeedback.revision ? pro6Feedback : TypingProFeedback()
        let protected=Set(customWords.keys).union(cachedReplacements.keys).union(cachedSnippets.keys)
        let ownedHistory:[String]
        let ownedPrefix:String
        if let owned=previousOwned,owned.document==textDocumentProxy.documentIdentifier,
           owned.after==autoWordAfter,!owned.history.isEmpty,
           previous.hasSuffix(owned.historyPrefix+owned.history.joined(separator:" ")+" ") {
            ownedHistory=owned.history;ownedPrefix=owned.historyPrefix
        } else {ownedHistory=[];ownedPrefix=prefix}
        func remember(_ last:String,original:String?=nil,history:[String],historyPrefix:String) {
            guard boundary==" ",let current=textDocumentProxy.documentContextBeforeInput else{return}
            let limited=Array(history.suffix(4))
            let dropped=history.dropLast(limited.count)
            let base=historyPrefix+(dropped.isEmpty ? "" : dropped.joined(separator:" ")+" ")
            autoPreviousWord=AutoPreviousWord(document:textDocumentProxy.documentIdentifier,
                prefix:String(current.dropLast(last.count).suffix(40)),word:last,after:autoWordAfter ?? "",
                originalBeforeCorrection:original,history:limited,historyPrefix:String(base.suffix(40)))
        }
        if let recovered=VietnameseAutoCorrect.sentenceRecovery(words:ownedHistory+[word],settings:vietnameseAutoCorrect,protected:protected,feedback:feedback),
           before.hasSuffix(recovered.original),
           let edit=FastTyping.edit(from:recovered.original,to:recovered.corrected) {
            let anchor=String(before.dropLast(recovered.original.count).suffix(40))
            for _ in 0..<edit.deleteCount{textDocumentProxy.deleteBackward()}
            if !edit.insertion.isEmpty{textDocumentProxy.insertText(edit.insertion)}
            let parts=recovered.corrected.split(separator:" ").map(String.init)
            recentWord=parts.last ?? word
            // Do not learn the superseded sentence as a new phrase.
            resetPhraseContext()
            remember(recentWord,history:parts,historyPrefix:anchor)
            return AutoCorrectionUndo(document:textDocumentProxy.documentIdentifier,prefix:anchor,original:recovered.original,corrected:recovered.corrected,after:autoWordAfter ?? "")
        }
        // Correct the preceding word only when it was also typed in this
        // keyboard session, the exact host context matches and the bigram
        // is one of our explicit patterns.
        if let owned=previousOwned,owned.document==textDocumentProxy.documentIdentifier,
           owned.after==autoWordAfter,previous.hasSuffix(owned.prefix+owned.word+" "),
           let recovered=(
                owned.originalBeforeCorrection.flatMap { VietnameseAutoCorrect.continuationRecovery(original:$0,corrected:owned.word,current:word,settings:vietnameseAutoCorrect,protected:protected,feedback:feedback) }
                ?? VietnameseAutoCorrect.contextualPairRecovery(previous:owned.word,current:word,settings:vietnameseAutoCorrect,protected:protected,feedback:feedback)
                ?? VietnameseAutoCorrect.pairRecovery(previous:owned.word,current:word,settings:vietnameseAutoCorrect,protected:protected,feedback:feedback)
           ),
           let edit=FastTyping.edit(from:owned.word+" "+word,to:recovered) {
            for _ in 0..<edit.deleteCount{textDocumentProxy.deleteBackward()}
            if !edit.insertion.isEmpty{textDocumentProxy.insertText(edit.insertion)}
            let parts=recovered.split(separator:" ").map(String.init)
            recentWord=parts.last ?? word
            // Align existing learning with the actual corrected previous word.
            if phraseChain.last==owned.word.lowercased(),parts.count==2 {
                phraseChain[phraseChain.count-1]=parts[0].lowercased()
                phraseStart=String((owned.prefix+parts[0]+" ").suffix(40))
            }
            remember(recentWord,history:parts,historyPrefix:owned.prefix)
            return AutoCorrectionUndo(document:owned.document,prefix:owned.prefix,original:owned.word+" "+word,corrected:recovered,after:owned.after)
        }
        let learned=learnWordsEnabled && !proPrivate && phraseRevision==PersonalPhraseStore.revision ? phraseModel : nil
        let following=(autoWordAfter ?? "").split(whereSeparator:{ $0.isWhitespace }).prefix(1).map { String($0.prefix(while:{ $0.isLetter })) }
        let choices=VietnameseAutoCorrect.choices(word:word,context:VietnameseAutoCorrect.context(previous),settings:vietnameseAutoCorrect,
              explicitVietnamese:useSmartBilingual && bilingualPreference == .vietnamese,english:SmartTyping.englishSet,known:SmartTyping.vietnameseSet,
              protected:protected,feedback:feedback,learned:learned,accentBuckets:SmartTyping.accentBuckets,following:following)
        guard let choice=choices.first,choice.automatic else{
            remember(word,history:ownedHistory+[word],historyPrefix:ownedPrefix)
            return nil
        }
        let corrected=EverydayLanguage.accent(choice.text,style:everyday7.accentStyle)
        guard let edit=FastTyping.edit(from:word,to:corrected) else{return nil}
        for _ in 0..<edit.deleteCount{textDocumentProxy.deleteBackward()}
        if !edit.insertion.isEmpty{textDocumentProxy.insertText(edit.insertion)}
        recentWord=corrected
        remember(corrected,original:word,history:ownedHistory+[corrected],historyPrefix:ownedPrefix)
        return AutoCorrectionUndo(document:textDocumentProxy.documentIdentifier,prefix:prefix,original:word,corrected:corrected,after:autoWordAfter ?? "")
    }
    func finishVietnameseCorrection(_ edit:AutoCorrectionUndo?,boundary:String) {
        guard var edit,textDocumentProxy.documentIdentifier==edit.document,
              (textDocumentProxy.documentContextBeforeInput ?? "").hasSuffix(edit.prefix+edit.corrected+boundary),
              (textDocumentProxy.documentContextAfterInput ?? "")==edit.after else{return}
        edit.boundary=boundary;edit.expectedBefore=textDocumentProxy.documentContextBeforeInput;autoCorrectionUndo=edit
    }
    @discardableResult func undoVietnameseCorrection()->Bool {
        guard let edit=autoCorrectionUndo else{return false}
        autoCorrectionUndo=nil
        let proxy=textDocumentProxy
        guard proxy.documentIdentifier==edit.document,(proxy.selectedText?.isEmpty ?? true),
              proxy.documentContextBeforeInput==edit.expectedBefore,
              (proxy.documentContextBeforeInput ?? "").hasSuffix(edit.prefix+edit.corrected+edit.boundary),
              (proxy.documentContextAfterInput ?? "")==edit.after else{return false}
        let snapshot=proSnapshot();defer{recordProEdit(snapshot)}
        resetAutoWord();autoPreviousWord=nil;resetPhraseContext();resetBilingualComposition()
        for _ in edit.corrected+edit.boundary{proxy.deleteBackward()}
        proxy.insertText(edit.original)
        if learnWordsEnabled,!proPrivate,!KeyboardSettings.privateTypingMode {
            if pro6FeedbackRevision != TypingProFeedback.revision{pro6Feedback=TypingProFeedback.current;pro6FeedbackRevision=TypingProFeedback.revision}
            let original=edit.original.split(separator:" ").map(String.init)
            let corrected=edit.corrected.split(separator:" ").map(String.init)
            if original.count==corrected.count {
                for (source,target) in zip(original,corrected) where source != target {
                    pro6Feedback.record(source:source,target:target,accept:false)
                }
            }
            TypingProFeedback.current=pro6Feedback
        }
        recentWord=edit.original.split(separator:" ").last.map(String.init) ?? "";knownWordBoundary=false;updateCandidates();tactileFeedback()
        return true
    }
}
