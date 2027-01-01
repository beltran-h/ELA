import Foundation

enum CurriculumData {
  static let trip: [TripDay] = [
    TripDay(date: 17, city: "Athens", title: "Arrival", note: "Airport, the room, coffee, a first walk. The lines are short. Don’t camp here."),
    TripDay(date: 18, city: "Thessaloniki", title: "The night", note: "Xpose, backstage, the promoter, people who walk up after you dance. This is the trip."),
    TripDay(date: 19, city: "Between", title: "The day after", note: "Recovery, food, someone from an app, a face you already met."),
    TripDay(date: 20, city: "Athens", title: "Second show", note: "Same rooms, new people, a few you already know. The party lines come back."),
    TripDay(date: 21, city: "Departure", title: "Leaving", note: "A taxi, a goodbye, an Instagram. You already know these if the nights went well.")
  ]

  static let kindLabel: [ScenarioKind: String] = [.pro: "Work", .social: "The room", .flirt: "Flirting", .curiosity: "What you do", .tourist: "If it comes up"]

  static let phoneticNotes: [(mark: String, means: String)] = [
    ("CAPS", "The stressed syllable. Say that one louder."),
    ("dh", "Like th in this. Greek δ."),
    ("th", "Like th in think. Greek θ."),
    ("kh", "Like ch in loch. Greek χ."),
    ("gh", "A softer, voiced kh. Greek γ before a, o, u."),
    ("y", "Greek γ before e or i, as in yes.")
  ]

  static let scenarios: [Scenario] = [
    Scenario(
      id: "approach",
      rank: 1,
      title: "Someone walks up",
      odds: 90,
      kind: .social,
      days: [18, 20],
      why: "At the party the room already knows why you’re there. This is the conversation. Learn it until it’s boring.",
      dialogues: [
        Dialogue(id: "approach-a", title: "Most likely", lines: [
          Line(id: "approach-a-0", speaker: .a, en: "Hey! Are you here for the party?", intent: "open", pieces: [Piece(el: "Γεια!", ph: "YA!"), Piece(el: "Είσαι εδώ", ph: "EE-se e-DHO"), Piece(el: "για το πάρτι;", ph: "ya to PAR-tee?")]),
          Line(id: "approach-a-1", speaker: .b, en: "Yeah, I’m performing tonight.", intent: "role", pieces: [Piece(el: "Ναι,", ph: "NE,"), Piece(el: "χορεύω", ph: "kho-RE-vo"), Piece(el: "απόψε.", ph: "a-PO-pse.")]),
          Line(id: "approach-a-2", speaker: .a, en: "Oh, really? What do you do?", intent: "ask-job", pieces: [Piece(el: "Αλήθεια;", ph: "a-LEE-thya?"), Piece(el: "Τι κάνεις;", ph: "TEE KA-nees?")]),
          Line(id: "approach-a-3", speaker: .b, en: "I’m one of the dancers. Are you local?", intent: "role-local", pieces: [Piece(el: "Είμαι ένας από τους χορευτές.", ph: "EE-me E-nas a-PO toos kho-ref-TES."), Piece(el: "Είσαι από εδώ;", ph: "EE-se a-PO e-DHO?")])
        ]),
        Dialogue(id: "approach-b", title: "If they think they know you", lines: [
          Line(id: "approach-b-0", speaker: .a, en: "Have we met before?", intent: "open", pieces: [Piece(el: "Τα έχουμε", ph: "ta E-khoo-me"), Piece(el: "ξαναπεί;", ph: "ksa-na-PEE?")]),
          Line(id: "approach-b-1", speaker: .b, en: "Maybe! I travel quite a bit for bear events.", intent: "travel", pieces: [Piece(el: "Μπορεί!", ph: "bo-REE!"), Piece(el: "Ταξιδεύω αρκετά", ph: "ta-ksi-DHE-vo ar-ke-TA"), Piece(el: "για bear πάρτι.", ph: "ya bear PAR-tee.")]),
          Line(id: "approach-b-2", speaker: .a, en: "That explains it.", intent: "react", pieces: [Piece(el: "Α,", ph: "A,"), Piece(el: "γι’ αυτό.", ph: "yaf-TO.")]),
          Line(id: "approach-b-3", speaker: .b, en: "What about you? Are you from around here?", intent: "local-q", pieces: [Piece(el: "Εσύ;", ph: "e-SEE?"), Piece(el: "Από εδώ γύρω", ph: "a-PO e-DHO YEE-ro"), Piece(el: "είσαι;", ph: "EE-se?")])
        ])
      ]
    ),
    Scenario(
      id: "backstage",
      rank: 2,
      title: "Backstage, another performer",
      odds: 90,
      kind: .pro,
      days: [18],
      why: "The other dancers and the crew are how the next booking happens. Same facts, said to a peer.",
      dialogues: [
        Dialogue(id: "backstage-a", title: "Most likely", lines: [
          Line(id: "backstage-a-0", speaker: .a, en: "Hey, is this your first time performing here?", intent: "first", pieces: [Piece(el: "Γεια,", ph: "YA,"), Piece(el: "πρώτη φορά", ph: "PRO-tee fo-RA"), Piece(el: "χορεύεις εδώ;", ph: "kho-RE-vees e-DHO?")]),
          Line(id: "backstage-a-1", speaker: .b, en: "Yeah, first time in Greece, actually.", intent: "first", pieces: [Piece(el: "Ναι,", ph: "NE,"), Piece(el: "πρώτη φορά", ph: "PRO-tee fo-RA"), Piece(el: "στην Ελλάδα.", ph: "stin e-LA-dha.")]),
          Line(id: "backstage-a-2", speaker: .a, en: "Nice! Where are you travelling from?", intent: "origin", pieces: [Piece(el: "Ωραία!", ph: "o-RE-a!"), Piece(el: "Από πού", ph: "a-PO POO"), Piece(el: "έρχεσαι;", ph: "ER-khe-se?")]),
          Line(id: "backstage-a-3", speaker: .b, en: "Barcelona. What about you?", intent: "origin", pieces: [Piece(el: "Από τη Βαρκελώνη.", ph: "a-PO tee var-ke-LO-nee."), Piece(el: "Εσύ;", ph: "e-SEE?")])
        ]),
        Dialogue(id: "backstage-b", title: "If they ask about the gig", lines: [
          Line(id: "backstage-b-0", speaker: .a, en: "How long have you been working with this party?", intent: "gig", pieces: [Piece(el: "Πόσο καιρό", ph: "PO-so ke-RO"), Piece(el: "δουλεύεις", ph: "dhoo-LE-vees"), Piece(el: "με αυτό το πάρτι;", ph: "me af-TO to PAR-tee?")]),
          Line(id: "backstage-b-1", speaker: .b, en: "Just tonight. I came for this.", intent: "gig", pieces: [Piece(el: "Μόνο απόψε.", ph: "MO-no a-PO-pse."), Piece(el: "Ήρθα γι’ αυτό.", ph: "EER-tha yaf-TO.")]),
          Line(id: "backstage-b-2", speaker: .a, en: "Do you travel often for gigs?", intent: "travel", pieces: [Piece(el: "Ταξιδεύεις συχνά", ph: "ta-ksi-DHE-vees sikh-NA"), Piece(el: "για δουλειές;", ph: "ya dhool-YES?")]),
          Line(id: "backstage-b-3", speaker: .b, en: "Quite a bit. Mostly bear events.", intent: "travel", pieces: [Piece(el: "Αρκετά.", ph: "ar-ke-TA."), Piece(el: "Κυρίως", ph: "kee-REE-os"), Piece(el: "bear πάρτι.", ph: "bear PAR-tee.")])
        ])
      ]
    ),
    Scenario(
      id: "promoter",
      rank: 3,
      title: "The promoter",
      odds: 90,
      kind: .pro,
      days: [18, 20],
      why: "Short, warm, and you give it back. This is the person who decides if you return.",
      dialogues: [
        Dialogue(id: "promoter-a", title: "Most likely", lines: [
          Line(id: "promoter-a-0", speaker: .a, en: "How’s everything going so far?", intent: "check", pieces: [Piece(el: "Πώς πάει", ph: "POS PA-ee"), Piece(el: "μέχρι τώρα;", ph: "ME-khree TO-ra?")]),
          Line(id: "promoter-a-1", speaker: .b, en: "Really good! Everyone’s been lovely.", intent: "praise", pieces: [Piece(el: "Πάρα πολύ καλά!", ph: "PA-ra po-LEE ka-LA!"), Piece(el: "Όλοι υπέροχοι.", ph: "O-lee ee-PE-ro-khee.")]),
          Line(id: "promoter-a-2", speaker: .a, en: "Enjoy your stay.", intent: "wish", pieces: [Piece(el: "Να περάσεις", ph: "na pe-RA-sees"), Piece(el: "όμορφα.", ph: "O-mor-fa.")]),
          Line(id: "promoter-a-3", speaker: .b, en: "I’m already thinking about coming back!", intent: "return", pieces: [Piece(el: "Σκέφτομαι ήδη", ph: "SKEF-to-me EE-dhee"), Piece(el: "να ξανάρθω!", ph: "na ksa-NAR-tho!")])
        ]),
        Dialogue(id: "promoter-b", title: "If they ask about Greece", lines: [
          Line(id: "promoter-b-0", speaker: .a, en: "Have you worked in Greece before?", intent: "first", pieces: [Piece(el: "Έχεις δουλέψει", ph: "E-khees dhoo-LEP-see"), Piece(el: "στην Ελλάδα", ph: "stin e-LA-dha"), Piece(el: "ξανά;", ph: "ksa-NA?")]),
          Line(id: "promoter-b-1", speaker: .b, en: "No, this is my first time.", intent: "first", pieces: [Piece(el: "Όχι,", ph: "OH-khee,"), Piece(el: "πρώτη φορά.", ph: "PRO-tee fo-RA.")]),
          Line(id: "promoter-b-2", speaker: .a, en: "Hopefully not your last!", intent: "return", pieces: [Piece(el: "Ελπίζω", ph: "el-PEE-zo"), Piece(el: "όχι η τελευταία!", ph: "OH-khee ee te-lef-TE-a!")]),
          Line(id: "promoter-b-3", speaker: .b, en: "That’s entirely up to you!", intent: "return", pieces: [Piece(el: "Από εσάς", ph: "a-PO e-SAS"), Piece(el: "εξαρτάται!", ph: "e-ksar-TA-te!")])
        ])
      ]
    ),
    Scenario(
      id: "recognised",
      rank: 4,
      title: "Someone knows your face",
      odds: 85,
      kind: .social,
      days: [18, 20],
      why: "If they follow you, you don’t start from zero. Take the compliment and ask where they’re from.",
      dialogues: [
        Dialogue(id: "recognised-a", title: "Most likely", lines: [
          Line(id: "recognised-a-0", speaker: .a, en: "Wait, are you Beltrán?", intent: "name", pieces: [Piece(el: "Στάσου,", ph: "STA-soo,"), Piece(el: "εσύ είσαι", ph: "e-SEE EE-se"), Piece(el: "ο Beltrán;", ph: "o Beltrán?")]),
          Line(id: "recognised-a-1", speaker: .b, en: "You got me! Do we know each other?", intent: "name", pieces: [Piece(el: "Με τσάκωσες!", ph: "me TSA-ko-ses!"), Piece(el: "Γνωριζόμαστε;", ph: "gno-ree-ZO-ma-ste?")]),
          Line(id: "recognised-a-2", speaker: .a, en: "I follow you on Instagram!", intent: "follow", pieces: [Piece(el: "Σε ακολουθώ", ph: "se a-koo-loo-THO"), Piece(el: "στο Instagram!", ph: "sto Instagram!")]),
          Line(id: "recognised-a-3", speaker: .b, en: "Oh, that’s lovely. Where are you from?", intent: "origin-q", pieces: [Piece(el: "Α, τι ωραία!", ph: "A, tee o-RE-a!"), Piece(el: "Από πού είσαι;", ph: "a-PO POO EE-se?")])
        ]),
        Dialogue(id: "recognised-b", title: "If it’s about the photos", lines: [
          Line(id: "recognised-b-0", speaker: .a, en: "I’ve seen your pictures before!", intent: "photos", pieces: [Piece(el: "Έχω δει", ph: "E-kho dhee"), Piece(el: "τις φωτογραφίες σου!", ph: "tees fo-to-gra-FEE-es soo!")]),
          Line(id: "recognised-b-1", speaker: .b, en: "Hopefully some of the good ones.", intent: "photos", pieces: [Piece(el: "Ελπίζω", ph: "el-PEE-zo"), Piece(el: "να ήταν οι καλές.", ph: "na EE-tan ee ka-LES.")]),
          Line(id: "recognised-b-2", speaker: .a, en: "Definitely!", intent: "react", pieces: [Piece(el: "Σίγουρα!", ph: "SEE-ghoo-ra!")]),
          Line(id: "recognised-b-3", speaker: .b, en: "So, are you here for the party?", intent: "party-q", pieces: [Piece(el: "Είσαι εδώ", ph: "EE-se e-DHO"), Piece(el: "για το πάρτι;", ph: "ya to PAR-tee?")])
        ])
      ]
    ),
    Scenario(
      id: "after",
      rank: 5,
      title: "Right after you perform",
      odds: 85,
      kind: .social,
      days: [18, 20],
      why: "The minute you step off, someone says something. Thank them, then ask one thing.",
      dialogues: [
        Dialogue(id: "after-a", title: "Most likely", lines: [
          Line(id: "after-a-0", speaker: .a, en: "You were amazing up there!", intent: "compliment", pieces: [Piece(el: "Ήσουν απίστευτος", ph: "EE-soon a-PI-stef-tos"), Piece(el: "εκεί πάνω!", ph: "e-KEE PA-no!")]),
          Line(id: "after-a-1", speaker: .b, en: "Thank you! Did you enjoy it?", intent: "thanks", pieces: [Piece(el: "Ευχαριστώ!", ph: "ef-khari-STO!"), Piece(el: "Σου άρεσε;", ph: "soo A-re-se?")]),
          Line(id: "after-a-2", speaker: .a, en: "Absolutely. Is this what you do?", intent: "ask-job", pieces: [Piece(el: "Πάρα πολύ.", ph: "PA-ra po-LEE."), Piece(el: "Αυτό είναι η δουλειά σου;", ph: "af-TO EE-ne ee dhool-YA soo?")]),
          Line(id: "after-a-3", speaker: .b, en: "It’s a big part of what I do. I travel for gigs.", intent: "job", pieces: [Piece(el: "Ναι, μεγάλο μέρος.", ph: "NE, me-GA-lo ME-ros."), Piece(el: "Ταξιδεύω για εμφανίσεις.", ph: "ta-ksi-DHE-vo ya em-fa-NEE-sees.")])
        ]),
        Dialogue(id: "after-b", title: "If they clocked that you had fun", lines: [
          Line(id: "after-b-0", speaker: .a, en: "You looked like you were having fun!", intent: "compliment", pieces: [Piece(el: "Φαινόσουν", ph: "fe-NO-soon"), Piece(el: "να το διασκεδάζεις!", ph: "na to dhya-ske-DHA-zees!")]),
          Line(id: "after-b-1", speaker: .b, en: "That’s the whole point.", intent: "flirt-light", pieces: [Piece(el: "Αυτό είναι", ph: "af-TO EE-ne"), Piece(el: "όλο το νόημα.", ph: "O-lo to NO-ee-ma.")]),
          Line(id: "after-b-2", speaker: .a, en: "Do you always dance at bear parties?", intent: "scene", pieces: [Piece(el: "Χορεύεις πάντα", ph: "kho-RE-vees PAN-da"), Piece(el: "σε bear πάρτι;", ph: "se bear PAR-tee?")]),
          Line(id: "after-b-3", speaker: .b, en: "Quite often. It’s my kind of crowd.", intent: "scene", pieces: [Piece(el: "Αρκετά συχνά.", ph: "ar-ke-TA sikh-NA."), Piece(el: "Είναι ο κόσμος μου.", ph: "EE-ne o KOZ-mos moo.")])
        ])
      ]
    ),
    Scenario(
      id: "flirt",
      rank: 6,
      title: "Flirting at the party",
      odds: 80,
      kind: .flirt,
      days: [18, 19, 20],
      why: "Keep it light and finish with a question. You don’t have to carry the whole thing.",
      dialogues: [
        Dialogue(id: "flirt-a", title: "Most likely", lines: [
          Line(id: "flirt-a-0", speaker: .a, en: "Are you having a good night?", intent: "night", pieces: [Piece(el: "Περνάς καλά", ph: "per-NAS ka-LA"), Piece(el: "απόψε;", ph: "a-PO-pse?")]),
          Line(id: "flirt-a-1", speaker: .b, en: "I am now. What about you?", intent: "flirt", pieces: [Piece(el: "Τώρα, ναι.", ph: "TO-ra, NE."), Piece(el: "Εσύ;", ph: "e-SEE?")]),
          Line(id: "flirt-a-2", speaker: .a, en: "Pretty good. Are you visiting?", intent: "visit", pieces: [Piece(el: "Καλά.", ph: "ka-LA."), Piece(el: "Είσαι από αλλού;", ph: "EE-se a-PO a-LOO?")]),
          Line(id: "flirt-a-3", speaker: .b, en: "Yeah, I’m here for work, but I’m making time for fun.", intent: "work-fun", pieces: [Piece(el: "Ναι, για δουλειά,", ph: "NE, ya dhool-YA,"), Piece(el: "αλλά χωράει", ph: "a-LA kho-RA-ee"), Piece(el: "και λίγο κέφι.", ph: "ke LEE-go KE-fee.")])
        ]),
        Dialogue(id: "flirt-b", title: "If they clock the accent", lines: [
          Line(id: "flirt-b-0", speaker: .a, en: "You’re not from around here, are you?", intent: "local", pieces: [Piece(el: "Δεν είσαι", ph: "dhen EE-se"), Piece(el: "από εδώ,", ph: "a-PO e-DHO,"), Piece(el: "ε;", ph: "e?")]),
          Line(id: "flirt-b-1", speaker: .b, en: "Is it that obvious?", intent: "flirt", pieces: [Piece(el: "Φαίνεται τόσο;", ph: "FE-ne-te TO-so?")]),
          Line(id: "flirt-b-2", speaker: .a, en: "A little!", intent: "react", pieces: [Piece(el: "Λίγο!", ph: "LEE-go!")]),
          Line(id: "flirt-b-3", speaker: .b, en: "I’m visiting from Barcelona. Do you live here?", intent: "origin", pieces: [Piece(el: "Ήρθα από τη Βαρκελώνη.", ph: "EER-tha a-PO tee var-ke-LO-nee."), Piece(el: "Εσύ εδώ μένεις;", ph: "e-SEE e-DHO ME-nees?")])
        ])
      ]
    ),
    Scenario(
      id: "mutual",
      rank: 7,
      title: "Through people you both know",
      odds: 80,
      kind: .social,
      days: [19, 20],
      why: "The scene is small. “Who do you know?” is the whole conversation.",
      dialogues: [
        Dialogue(id: "mutual-a", title: "Most likely", lines: [
          Line(id: "mutual-a-0", speaker: .a, en: "I think we have friends in common.", intent: "mutual", pieces: [Piece(el: "Νομίζω", ph: "no-MEE-zo"), Piece(el: "έχουμε", ph: "E-khoo-me"), Piece(el: "κοινούς φίλους.", ph: "kee-NOOS FEE-loos.")]),
          Line(id: "mutual-a-1", speaker: .b, en: "Oh yeah? Who do you know?", intent: "mutual", pieces: [Piece(el: "Αλήθεια;", ph: "a-LEE-thya?"), Piece(el: "Ποιους ξέρεις;", ph: "pyoos KSE-rees?")]),
          Line(id: "mutual-a-2", speaker: .a, en: "A few people from the bear scene.", intent: "scene", pieces: [Piece(el: "Μερικούς", ph: "me-ree-KOOS"), Piece(el: "από τη bear σκηνή.", ph: "a-PO tee bear skee-NEE.")]),
          Line(id: "mutual-a-3", speaker: .b, en: "Small world! Which parties do you go to?", intent: "scene-q", pieces: [Piece(el: "Μικρός ο κόσμος!", ph: "mee-KROS o KOZ-mos!"), Piece(el: "Σε ποια πάρτι", ph: "se pya PAR-tee"), Piece(el: "βρίσκεσαι;", ph: "VREE-ske-se?")])
        ]),
        Dialogue(id: "mutual-b", title: "If they ask how you know everyone", lines: [
          Line(id: "mutual-b-0", speaker: .a, en: "How do you know everyone here?", intent: "network", pieces: [Piece(el: "Πώς τους ξέρεις", ph: "POS toos KSE-rees"), Piece(el: "όλους εδώ;", ph: "O-loos e-DHO?")]),
          Line(id: "mutual-b-1", speaker: .b, en: "Mostly through the international bear scene.", intent: "network", pieces: [Piece(el: "Κυρίως", ph: "kee-REE-os"), Piece(el: "από τη διεθνή", ph: "a-PO tee dhee-eth-NEE"), Piece(el: "bear σκηνή.", ph: "bear skee-NEE.")]),
          Line(id: "mutual-b-2", speaker: .a, en: "That’s quite a network!", intent: "react", pieces: [Piece(el: "Ωραίο δίκτυο!", ph: "o-RE-o DHEE-ktee-o!")]),
          Line(id: "mutual-b-3", speaker: .b, en: "It is. You end up seeing the same faces everywhere.", intent: "network", pieces: [Piece(el: "Είναι.", ph: "EE-ne."), Piece(el: "Βλέπεις τα ίδια πρόσωπα", ph: "VLE-pees ta EE-dhya PRO-so-pa"), Piece(el: "παντού.", ph: "pan-DOO.")])
        ])
      ]
    ),
    Scenario(
      id: "app",
      rank: 8,
      title: "Someone from an app",
      odds: 75,
      kind: .flirt,
      days: [19],
      why: "The meeting is short. Say why you’re in Greece, say until when, then ask if they’re from here.",
      dialogues: [
        Dialogue(id: "app-a", title: "Most likely", lines: [
          Line(id: "app-a-0", speaker: .a, en: "So what brings you to Greece?", intent: "why", pieces: [Piece(el: "Τι σε φέρνει", ph: "TEE se FER-nee"), Piece(el: "στην Ελλάδα;", ph: "stin e-LA-dha?")]),
          Line(id: "app-a-1", speaker: .b, en: "Work, actually. I’m dancing at a couple of events.", intent: "job", pieces: [Piece(el: "Δουλειά, βασικά.", ph: "dhool-YA, va-see-KA."), Piece(el: "Χορεύω", ph: "kho-RE-vo"), Piece(el: "σε ένα-δυο πάρτι.", ph: "se E-na DHEE-o PAR-tee.")]),
          Line(id: "app-a-2", speaker: .a, en: "That’s interesting!", intent: "react", pieces: [Piece(el: "Ενδιαφέρον!", ph: "en-dhya-FE-ron!")]),
          Line(id: "app-a-3", speaker: .b, en: "And you? Are you from here?", intent: "local-q", pieces: [Piece(el: "Εσύ;", ph: "e-SEE?"), Piece(el: "Από εδώ είσαι;", ph: "a-PO e-DHO EE-se?")])
        ]),
        Dialogue(id: "app-b", title: "If they ask how long", lines: [
          Line(id: "app-b-0", speaker: .a, en: "How long are you staying?", intent: "duration", pieces: [Piece(el: "Πόσες μέρες", ph: "PO-ses ME-res"), Piece(el: "μένεις;", ph: "ME-nees?")]),
          Line(id: "app-b-1", speaker: .b, en: "Until the 21st.", intent: "duration", pieces: [Piece(el: "Μέχρι τις 21.", ph: "ME-khree tees EE-ko-see MEE-a.")]),
          Line(id: "app-b-2", speaker: .a, en: "That’s not very long!", intent: "react", pieces: [Piece(el: "Λίγο είναι!", ph: "LEE-go EE-ne!")]),
          Line(id: "app-b-3", speaker: .b, en: "I know. We’ll have to enjoy it.", intent: "plan", pieces: [Piece(el: "Το ξέρω.", ph: "to KSE-ro."), Piece(el: "Ας το χαρούμε.", ph: "as to kha-ROO-me.")])
        ])
      ]
    ),
    Scenario(
      id: "job",
      rank: 9,
      title: "They ask what you do",
      odds: 70,
      kind: .curiosity,
      days: [17, 18, 19, 20],
      why: "One sentence about the work, then hand it back. You don’t owe the full bio.",
      dialogues: [
        Dialogue(id: "job-a", title: "Most likely", lines: [
          Line(id: "job-a-0", speaker: .a, en: "So what do you do?", intent: "ask-job", pieces: [Piece(el: "Τι δουλειά", ph: "TEE dhool-YA"), Piece(el: "κάνεις;", ph: "KA-nees?")]),
          Line(id: "job-a-1", speaker: .b, en: "I dance, I model, and I make content.", intent: "job", pieces: [Piece(el: "Χορεύω,", ph: "kho-RE-vo,"), Piece(el: "κάνω μοντέλο", ph: "KA-no mo-DE-lo"), Piece(el: "και φτιάχνω content.", ph: "ke FTYAKH-no content.")]),
          Line(id: "job-a-2", speaker: .a, en: "That’s quite a combination!", intent: "react", pieces: [Piece(el: "Ωραίος συνδυασμός!", ph: "o-RE-os sin-dhya-ZMOS!")]),
          Line(id: "job-a-3", speaker: .b, en: "I don’t get bored, at least. What about you?", intent: "handoff", pieces: [Piece(el: "Δεν βαριέμαι,", ph: "dhen va-ree-EH-me,"), Piece(el: "τουλάχιστον.", ph: "too-LA-khee-ston."), Piece(el: "Εσύ;", ph: "e-SEE?")])
        ]),
        Dialogue(id: "job-b", title: "If they ask about the content", lines: [
          Line(id: "job-b-0", speaker: .a, en: "Do you work in social media?", intent: "social", pieces: [Piece(el: "Δουλεύεις", ph: "dhoo-LE-vees"), Piece(el: "στα social;", ph: "sta social?")]),
          Line(id: "job-b-1", speaker: .b, en: "Yeah, I make content and I dance.", intent: "job", pieces: [Piece(el: "Ναι,", ph: "NE,"), Piece(el: "φτιάχνω content", ph: "FTYAKH-no content"), Piece(el: "και χορεύω.", ph: "ke kho-RE-vo.")]),
          Line(id: "job-b-2", speaker: .a, en: "What kind?", intent: "kind", pieces: [Piece(el: "Τι είδους;", ph: "TEE EE-dhoos?")]),
          Line(id: "job-b-3", speaker: .b, en: "Mostly fashion, lifestyle, and some bolder stuff.", intent: "job", pieces: [Piece(el: "Κυρίως μόδα,", ph: "kee-REE-os MO-dha,"), Piece(el: "lifestyle", ph: "lifestyle"), Piece(el: "και μερικά πιο τολμηρά.", ph: "ke me-ree-KA pyo tol-mee-RA.")])
        ])
      ]
    ),
    Scenario(
      id: "hotel",
      rank: 10,
      title: "Hotel and the building",
      odds: 55,
      kind: .tourist,
      days: [17, 18, 20],
      why: "Front desk, the lift, the person on your floor. Same four facts. Don’t give this more time than the party.",
      dialogues: [
        Dialogue(id: "hotel-a", title: "Most likely", lines: [
          Line(id: "hotel-a-0", speaker: .a, en: "Are you here on holiday?", intent: "why", pieces: [Piece(el: "Είσαι εδώ", ph: "EE-se e-DHO"), Piece(el: "για διακοπές;", ph: "ya dhya-ko-PES?")]),
          Line(id: "hotel-a-1", speaker: .b, en: "A little. I came for work too.", intent: "work", pieces: [Piece(el: "Λίγο.", ph: "LEE-go."), Piece(el: "Ήρθα και για δουλειά.", ph: "EER-tha ke ya dhool-YA.")]),
          Line(id: "hotel-a-2", speaker: .a, en: "What kind of work?", intent: "ask-job", pieces: [Piece(el: "Τι δουλειά;", ph: "TEE dhool-YA?")]),
          Line(id: "hotel-a-3", speaker: .b, en: "I’m performing at a couple of parties.", intent: "job", pieces: [Piece(el: "Χορεύω", ph: "kho-RE-vo"), Piece(el: "σε ένα-δυο πάρτι.", ph: "se E-na DHEE-o PAR-tee.")])
        ]),
        Dialogue(id: "hotel-b", title: "If they ask how long", lines: [
          Line(id: "hotel-b-0", speaker: .a, en: "Have you been here long?", intent: "duration", pieces: [Piece(el: "Μένεις καιρό", ph: "ME-nees ke-RO"), Piece(el: "εδώ;", ph: "e-DHO?")]),
          Line(id: "hotel-b-1", speaker: .b, en: "Just two nights. I’m doing Athens and Thessaloniki.", intent: "cities", pieces: [Piece(el: "Δύο βράδια μόνο.", ph: "DHEE-o VRA-dhya MO-no."), Piece(el: "Πάω Αθήνα", ph: "PA-o a-THEE-na"), Piece(el: "και Θεσσαλονίκη.", ph: "ke the-sa-lo-NEE-kee.")]),
          Line(id: "hotel-b-2", speaker: .a, en: "Oh, nice!", intent: "react", pieces: [Piece(el: "Α, ωραία!", ph: "A, o-RE-a!")]),
          Line(id: "hotel-b-3", speaker: .b, en: "Have you been to Thessaloniki?", intent: "city-q", pieces: [Piece(el: "Έχεις πάει", ph: "E-khees PA-ee"), Piece(el: "Θεσσαλονίκη;", ph: "the-sa-lo-NEE-kee?")])
        ])
      ]
    ),
    Scenario(
      id: "taxi",
      rank: 11,
      title: "Taxi and the airport",
      odds: 40,
      kind: .tourist,
      days: [17, 21],
      why: "You’ll say this twice: landing, and the last morning. It’s the same story in fewer words.",
      dialogues: [
        Dialogue(id: "taxi-a", title: "Most likely", lines: [
          Line(id: "taxi-a-0", speaker: .a, en: "Is this your first time in Greece?", intent: "first", pieces: [Piece(el: "Πρώτη φορά", ph: "PRO-tee fo-RA"), Piece(el: "στην Ελλάδα;", ph: "stin e-LA-dha?")]),
          Line(id: "taxi-a-1", speaker: .b, en: "Yes! I’m really looking forward to exploring.", intent: "first", pieces: [Piece(el: "Ναι!", ph: "NE!"), Piece(el: "Ανυπομονώ", ph: "a-nee-po-mo-NO"), Piece(el: "να την εξερευνήσω.", ph: "na teen e-kse-rev-NEE-so.")]),
          Line(id: "taxi-a-2", speaker: .a, en: "Where are you staying?", intent: "where", pieces: [Piece(el: "Πού μένεις;", ph: "POO ME-nees?")]),
          Line(id: "taxi-a-3", speaker: .b, en: "Athens for now. Then Thessaloniki.", intent: "cities", pieces: [Piece(el: "Αθήνα", ph: "a-THEE-na"), Piece(el: "προς το παρόν.", ph: "pros to pa-RON."), Piece(el: "Μετά Θεσσαλονίκη.", ph: "me-TA the-sa-lo-NEE-kee.")])
        ]),
        Dialogue(id: "taxi-b", title: "If they ask if it’s work", lines: [
          Line(id: "taxi-b-0", speaker: .a, en: "Are you travelling for business?", intent: "why", pieces: [Piece(el: "Για δουλειά", ph: "ya dhool-YA"), Piece(el: "ταξιδεύεις;", ph: "ta-ksi-DHE-vees?")]),
          Line(id: "taxi-b-1", speaker: .b, en: "Sort of. I’m here for a performance.", intent: "job", pieces: [Piece(el: "Κάπως έτσι.", ph: "KA-pos ET-see."), Piece(el: "Ήρθα για μια εμφάνιση.", ph: "EER-tha ya mya em-FA-nee-see.")]),
          Line(id: "taxi-b-2", speaker: .a, en: "What do you do there?", intent: "ask-job", pieces: [Piece(el: "Τι κάνεις", ph: "TEE KA-nees"), Piece(el: "εκεί;", ph: "e-KEE?")]),
          Line(id: "taxi-b-3", speaker: .b, en: "I dance at nightlife events.", intent: "job", pieces: [Piece(el: "Χορεύω", ph: "kho-RE-vo"), Piece(el: "σε νυχτερινά πάρτι.", ph: "se nee-khte-ree-NA PAR-tee.")])
        ])
      ]
    ),
    Scenario(
      id: "cafe",
      rank: 12,
      title: "A café or a table",
      odds: 35,
      kind: .tourist,
      days: [17, 19],
      why: "Uncommon, and the lines are short. Only after the party scenes feel easy.",
      dialogues: [
        Dialogue(id: "cafe-a", title: "Most likely", lines: [
          Line(id: "cafe-a-0", speaker: .a, en: "Is anyone sitting here?", intent: "seat", pieces: [Piece(el: "Κάθεται κανείς", ph: "KA-the-te ka-NEES"), Piece(el: "εδώ;", ph: "e-DHO?")]),
          Line(id: "cafe-a-1", speaker: .b, en: "No, go ahead.", intent: "seat", pieces: [Piece(el: "Όχι,", ph: "OH-khee,"), Piece(el: "κάτσε.", ph: "KA-tse.")]),
          Line(id: "cafe-a-2", speaker: .a, en: "Thanks! Are you in Athens for a few days?", intent: "visit", pieces: [Piece(el: "Ευχαριστώ!", ph: "ef-khari-STO!"), Piece(el: "Είσαι για λίγες μέρες", ph: "EE-se ya LEE-yes ME-res"), Piece(el: "στην Αθήνα;", ph: "stin a-THEE-na?")]),
          Line(id: "cafe-a-3", speaker: .b, en: "Yeah, just a few days. First time here.", intent: "first", pieces: [Piece(el: "Ναι, λίγες μέρες.", ph: "NE, LEE-yes ME-res."), Piece(el: "Πρώτη φορά εδώ.", ph: "PRO-tee fo-RA e-DHO.")])
        ]),
        Dialogue(id: "cafe-b", title: "If they ask what to order", lines: [
          Line(id: "cafe-b-0", speaker: .a, en: "What should I order?", intent: "food", pieces: [Piece(el: "Τι να", ph: "TEE na"), Piece(el: "παραγγείλω;", ph: "pa-ran-GEE-lo?")]),
          Line(id: "cafe-b-1", speaker: .b, en: "I’m still figuring the food out myself!", intent: "food", pieces: [Piece(el: "Ακόμα", ph: "a-KO-ma"), Piece(el: "το μαθαίνω", ph: "to ma-THE-no"), Piece(el: "κι εγώ!", ph: "kee e-GHO!")]),
          Line(id: "cafe-b-2", speaker: .a, en: "Where are you from?", intent: "origin", pieces: [Piece(el: "Από πού", ph: "a-PO POO"), Piece(el: "είσαι;", ph: "EE-se?")]),
          Line(id: "cafe-b-3", speaker: .b, en: "Barcelona. What would you tell me to try?", intent: "origin", pieces: [Piece(el: "Από τη Βαρκελώνη.", ph: "a-PO tee var-ke-LO-nee."), Piece(el: "Τι μου προτείνεις;", ph: "TEE moo pro-TEE-nees?")])
        ])
      ]
    ),
    Scenario(
      id: "sight",
      rank: 13,
      title: "Someone on the street",
      odds: 25,
      kind: .tourist,
      days: [17, 19],
      why: "A photo request, then one question. Lowest odds on the trip. Glance, don’t grind.",
      dialogues: [
        Dialogue(id: "sight-a", title: "Most likely", lines: [
          Line(id: "sight-a-0", speaker: .a, en: "Would you take a picture of me?", intent: "photo", pieces: [Piece(el: "Μου βγάζεις", ph: "moo VGA-zees"), Piece(el: "μια φωτογραφία;", ph: "mya fo-to-gra-FEE-a?")]),
          Line(id: "sight-a-1", speaker: .b, en: "Of course!", intent: "yes", pieces: [Piece(el: "Φυσικά!", ph: "fi-see-KA!")]),
          Line(id: "sight-a-2", speaker: .a, en: "Thank you so much. Are you travelling alone?", intent: "alone", pieces: [Piece(el: "Ευχαριστώ πολύ.", ph: "ef-khari-STO po-LEE."), Piece(el: "Ταξιδεύεις μόνος;", ph: "ta-ksi-DHE-vees MO-nos?")]),
          Line(id: "sight-a-3", speaker: .b, en: "Yeah, I’m here for work, but I’m looking around too.", intent: "work", pieces: [Piece(el: "Ναι, για δουλειά,", ph: "NE, ya dhool-YA,"), Piece(el: "αλλά κοιτάω", ph: "a-LA kee-TA-o"), Piece(el: "και την πόλη.", ph: "ke teen PO-lee.")])
        ]),
        Dialogue(id: "sight-b", title: "If you’re both looking at the same thing", lines: [
          Line(id: "sight-b-0", speaker: .a, en: "Have you been here before?", intent: "first", pieces: [Piece(el: "Έχεις", ph: "E-khees"), Piece(el: "ξανάρθει;", ph: "ksa-NAR-thee?")]),
          Line(id: "sight-b-1", speaker: .b, en: "No, first time!", intent: "first", pieces: [Piece(el: "Όχι,", ph: "OH-khee,"), Piece(el: "πρώτη φορά!", ph: "PRO-tee fo-RA!")]),
          Line(id: "sight-b-2", speaker: .a, en: "What do you think so far?", intent: "opinion", pieces: [Piece(el: "Πώς σου φαίνεται", ph: "POS soo FE-ne-te"), Piece(el: "μέχρι τώρα;", ph: "ME-khree TO-ra?")]),
          Line(id: "sight-b-3", speaker: .b, en: "I really like it. I wish I had more time.", intent: "opinion", pieces: [Piece(el: "Μου αρέσει πολύ.", ph: "moo a-RE-see po-LEE."), Piece(el: "Μακάρι να είχα", ph: "ma-KA-ree na EE-kha"), Piece(el: "πιο πολύ χρόνο.", ph: "pyo po-LEE KHRO-no.")])
        ])
      ]
    )
  ]

  static let anchors: [Line] = [
    Line(id: "core-name", speaker: .b, en: "My name is Beltrán.", intent: "name", pieces: [Piece(el: "Με λένε", ph: "me LE-ne"), Piece(el: "Beltrán.", ph: "Beltrán.")]),
    Line(id: "core-you", speaker: .b, en: "What’s your name?", intent: "name-q", pieces: [Piece(el: "Πώς σε λένε;", ph: "POS se LE-ne?")]),
    Line(id: "core-from", speaker: .b, en: "I’m from Barcelona.", intent: "origin", pieces: [Piece(el: "Είμαι", ph: "EE-me"), Piece(el: "από τη Βαρκελώνη.", ph: "a-PO tee var-ke-LO-nee.")]),
    Line(id: "core-first", speaker: .b, en: "First time in Greece.", intent: "first", pieces: [Piece(el: "Πρώτη φορά", ph: "PRO-tee fo-RA"), Piece(el: "στην Ελλάδα.", ph: "stin e-LA-dha.")]),
    Line(id: "core-work", speaker: .b, en: "I’m here for work.", intent: "work", pieces: [Piece(el: "Είμαι εδώ", ph: "EE-me e-DHO"), Piece(el: "για δουλειά.", ph: "ya dhool-YA.")]),
    Line(id: "core-tonight", speaker: .b, en: "I’m performing tonight.", intent: "role", pieces: [Piece(el: "Χορεύω", ph: "kho-RE-vo"), Piece(el: "απόψε.", ph: "a-PO-pse.")]),
    Line(id: "core-local", speaker: .b, en: "Are you from here?", intent: "local-q", pieces: [Piece(el: "Είσαι", ph: "EE-se"), Piece(el: "από εδώ;", ph: "a-PO e-DHO?")]),
    Line(id: "core-thanks", speaker: .b, en: "Thank you so much.", intent: "thanks", pieces: [Piece(el: "Ευχαριστώ", ph: "ef-khari-STO"), Piece(el: "πολύ.", ph: "po-LEE.")]),
    Line(id: "core-glad", speaker: .b, en: "Nice to meet you.", intent: "glad", pieces: [Piece(el: "Χάρηκα.", ph: "KHA-ree-ka.")]),
    Line(id: "core-later", speaker: .b, en: "Talk later!", intent: "bye", pieces: [Piece(el: "Τα λέμε!", ph: "ta LE-me!")]),
    Line(id: "core-text", speaker: .b, en: "Text me.", intent: "bye", pieces: [Piece(el: "Στείλε μου", ph: "STEE-le moo"), Piece(el: "μήνυμα.", ph: "MEE-nee-ma.")])
  ]

  static let decoys: [String] = ["όχι", "χθες", "ποτέ", "αύριο", "τίποτα", "συγγνώμη", "νερό", "καφέ", "αριστερά", "ακριβό", "δεν ξέρω", "το πρωί"]
}
