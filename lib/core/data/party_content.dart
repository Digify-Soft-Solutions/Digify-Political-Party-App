import '../localization/app_strings.dart';

/// Centralized factual and draft-constitution content supplied by the owner.
/// Clearly separated from demonstration-only mock records in `demo_data.dart`.
class PartyContent {
  PartyContent._();

  static const BiText constitutionStatus = BiText(
    'पार्टी संविधान — पंजीकरण हेतु प्रारूप',
    'Party Constitution — Registration Draft',
  );

  static const BiText preambleStatusNote = BiText(
    'मूल हिंदी प्रस्तावना एवं पूर्ण अनुच्छेदों का पाठ मालिक द्वारा मूल दस्तावेज़ उपलब्ध कराए जाने पर अद्यतन किया जाएगा।',
    'Complete Hindi preamble and verbatim clauses will be updated once the owner provides the full source document.',
  );

  /// Article 5 — Ten Declared Objectives (Draft Constitution)
  static const List<BiText> article5Objectives = [
    BiText(
      '1. भारत की एकता और अखंडता को सुदृढ़ करना।',
      '1. Strengthening India’s unity and integrity.',
    ),
    BiText(
      '2. भ्रष्टाचार-मुक्त शासन की स्थापना करना।',
      '2. Establishing corruption-free governance.',
    ),
    BiText(
      '3. रोजगार सृजन और उद्यमिता को बढ़ावा देना।',
      '3. Promoting employment generation and entrepreneurship.',
    ),
    BiText(
      '4. किसानों की आय में वृद्धि करना।',
      '4. Increasing farmers’ income.',
    ),
    BiText(
      '5. महिलाओं का सामाजिक और आर्थिक सशक्तिकरण।',
      '5. Social and economic empowerment of women.',
    ),
    BiText(
      '6. गुणवत्तापूर्ण शिक्षा और स्वास्थ्य सेवाओं तक पहुँच।',
      '6. Access to quality education and healthcare.',
    ),
    BiText(
      '7. युवाओं को नेतृत्व के अवसर प्रदान करना।',
      '7. Providing leadership opportunities to young people.',
    ),
    BiText(
      '8. पर्यावरण संरक्षण।',
      '8. Environmental protection.',
    ),
    BiText(
      '9. डिजिटल और तकनीकी विकास।',
      '9. Digital and technological development.',
    ),
    BiText(
      '10. राष्ट्रीय सुरक्षा को सुदृढ़ करना।',
      '10. Strengthening national security.',
    ),
  ];

  /// Articles 7–10 — Membership Eligibility, Rights, Duties
  static const List<BiText> membershipEligibility = [
    BiText('भारतीय नागरिकता।', 'Indian citizenship.'),
    BiText(
      'आयु 18 वर्ष से अधिक (प्रारूप संविधान के अनुसार)।',
      'Age above 18 years (as worded in the supplied draft).',
    ),
    BiText(
      'किसी अन्य राजनीतिक दल का सक्रिय सदस्य न होना।',
      'Not an active member of another political party.',
    ),
    BiText(
      'पार्टी संविधान एवं नियमों का पालन करने की सहमति।',
      'Agreement to comply with the party constitution and rules.',
    ),
  ];

  static const List<BiText> membershipRights = [
    BiText(
      'संविधान में निर्दिष्ट अनुसार मतदान का अधिकार।',
      'Voting rights as specified in the constitution.',
    ),
    BiText(
      'संविधान में निर्दिष्ट अनुसार चुनाव लड़ने का अधिकार।',
      'Right to contest elections as specified in the constitution.',
    ),
    BiText(
      'संगठनात्मक बैठकों में सहभागिता।',
      'Participation in organizational meetings.',
    ),
  ];

  static const List<BiText> membershipDuties = [
    BiText('पार्टी अनुशासन बनाए रखना।', 'Maintain party discipline.'),
    BiText('पार्टी संविधान का पालन करना।', 'Follow the party constitution.'),
    BiText('जनसेवा करना।', 'Perform public service.'),
  ];

  /// Owner-supplied Party Journey & Milestones (2009–2040)
  static const List<JourneyMilestone> journeyMilestones = [
    JourneyMilestone(
      year: '22 Jan 2009',
      title: BiText(
        'एक संकल्प की शुरुआत (कानपुर)',
        'Beginning of a Pledge (Kanpur)',
      ),
      description: BiText(
        'अनेन्द्र कुमार सिंह क्रांतिकारी एवं पाँच घनिष्ठ मित्रों (संस्थापक सदस्य श्री सुधीर गुप्ता सहित) द्वारा सूर्य विहार कॉलोनी, कानपुर में पार्टी की नींव रखने का संकल्प एवं ऑरकुट पर "मिशन भ्रष्टाचार मुक्त भारत" की शुरुआत।',
        'Founded in Surya Vihar Colony, Kanpur by Anendra Kumar Singh Krantikari with 5 friends (including founding member Shri Sudhir Gupta); launched "Mission Bhrashtachar Mukt Bharat" on Orkut.',
      ),
    ),
    JourneyMilestone(
      year: '2009–2025',
      title: BiText(
        'संगठनात्मक विस्तार एवं सेवा यात्रा',
        'Organizational Outreach & Service Journey',
      ),
      description: BiText(
        'कानपुर, रायबरेली, वाराणसी, मैनपुरी, आगरा, मेरठ और लखनऊ सहित विभिन्न शहरों में संपर्क एवं जन-जागरूकता अभियान।',
        'Sustained civic outreach across Kanpur, Raebareli, Varanasi, Mainpuri, Agra, Meerut, Lucknow, and beyond.',
      ),
    ),
    JourneyMilestone(
      year: '22 Jan 2027',
      title: BiText(
        'भारत निर्वाचन आयोग में पंजीकरण आवेदन',
        'ECI Political Party Registration Application',
      ),
      description: BiText(
        'राष्ट्रीय परिवर्तन पार्टी (अखंड भारत) की औपचारिक राजनीतिक स्थापना एवं पंजीकरण हेतु भारत निर्वाचन आयोग में आवेदन की घोषणा।',
        'Formal announcement to apply to the Election Commission of India for official political party registration.',
      ),
    ),
    JourneyMilestone(
      year: 'Mission 2029',
      title: BiText(
        'राष्ट्रीय लोकसभा मिशन 2029',
        'National Lok Sabha Mission 2029',
      ),
      description: BiText(
        'स्वच्छ, पारदर्शी और जनहितकारी राजनीति के साथ राष्ट्रीय लोकतांत्रिक सहभागिता का लक्ष्य।',
        'Preparing for national democratic participation with clean, transparent, and public-welfare governance.',
      ),
    ),
    JourneyMilestone(
      year: '2035–2040',
      title: BiText(
        '2035 तक विकसित भारत व 2040 राष्ट्र निर्माण लक्ष्य',
        'Viksit Bharat 2035 & Nation Building 2040',
      ),
      description: BiText(
        'ईमानदार राजनीति व ईमानदार आर्थिक स्वावलंबन के समानांतर सिद्धांत पर एक सशक्त, विकसित और समृद्ध भारत का लक्ष्य।',
        'Long-term vision for a self-reliant, developed India guided by parallel ethics in public life and enterprise.',
      ),
    ),
  ];

  /// Leadership National Designations (Men's & Women's Structure)
  static const List<BiText> nationalDesignations = [
    BiText('राष्ट्रीय अध्यक्ष', 'National President'),
    BiText('राष्ट्रीय कार्यकारी अध्यक्ष', 'National Working President'),
    BiText('राष्ट्रीय महासचिव', 'National General Secretary'),
    BiText('राष्ट्रीय सचिव', 'National Secretary'),
    BiText('राष्ट्रीय कोषाध्यक्ष', 'National Treasurer'),
    BiText('राष्ट्रीय प्रवक्ता', 'National Spokesperson'),
  ];

  /// Proposed Operational Hierarchy (Pending Formal Confirmation)
  static const List<ProposedLevelItem> proposedOperationalHierarchy = [
    ProposedLevelItem(
      level: BiText('1. राष्ट्रीय अध्यक्ष', '1. National President'),
      note: BiText('शीर्ष राष्ट्रीय नेतृत्व', 'Apex National Leadership'),
      confirmed: true,
    ),
    ProposedLevelItem(
      level: BiText('2. ज़ोन प्रमुख', '2. Zone Head'),
      note: BiText(
        '3 से 4 राज्यों का समूह (प्रस्तावित — पुष्टि लंबित)',
        'Cluster of 3 to 4 states (Proposed — pending confirmation)',
      ),
      confirmed: false,
    ),
    ProposedLevelItem(
      level: BiText('3. प्रदेश प्रमुख', '3. State Head'),
      note: BiText('राज्य स्तरीय समन्वय (प्रस्तावित)', 'State-level coordination (Proposed)'),
      confirmed: false,
    ),
    ProposedLevelItem(
      level: BiText('4. संभाग प्रमुख', '4. Division Head'),
      note: BiText('संभाग स्तरीय समन्वय (प्रस्तावित)', 'Division-level coordination (Proposed)'),
      confirmed: false,
    ),
    ProposedLevelItem(
      level: BiText('5. जिला प्रमुख', '5. District Leader'),
      note: BiText('जिला स्तरीय संचालन (प्रस्तावित)', 'District-level operations (Proposed)'),
      confirmed: false,
    ),
    ProposedLevelItem(
      level: BiText('6. तहसील प्रमुख', '6. Tehsil Leader'),
      note: BiText('तहसील स्तरीय संचालन (प्रस्तावित)', 'Tehsil-level operations (Proposed)'),
      confirmed: false,
    ),
    ProposedLevelItem(
      level: BiText('7. ब्लॉक प्रमुख', '7. Block Leader'),
      note: BiText('ब्लॉक स्तरीय संचालन (प्रस्तावित)', 'Block-level operations (Proposed)'),
      confirmed: false,
    ),
    ProposedLevelItem(
      level: BiText('8. ग्राम पंचायत प्रमुख', '8. Gram Panchayat Leader'),
      note: BiText('ग्राम पंचायत स्तर (प्रस्तावित)', 'Gram Panchayat level (Proposed)'),
      confirmed: false,
    ),
    ProposedLevelItem(
      level: BiText('9. कार्यकर्ता', '9. Worker'),
      note: BiText('जमीनी स्तर पर जनसेवा (प्रस्तावित)', 'Grassroots public service (Proposed)'),
      confirmed: false,
    ),
  ];

  /// Articles 20–22 — Official Wings (Morchas)
  static const List<MorchaArticleItem> morchas = [
    MorchaArticleItem(
      articleNo: 'Article 20',
      articleNoHi: 'अनुच्छेद 20',
      title: BiText('महिला मोर्चा', 'Mahila Morcha'),
      description: BiText(
        'अनुच्छेद 20: महिलाओं के अधिकारों की रक्षा और नेतृत्व विकास हेतु समर्पित संगठनात्मक मोर्चा।',
        'Article 20: Organizational wing dedicated to women’s rights and leadership development.',
      ),
    ),
    MorchaArticleItem(
      articleNo: 'Article 21',
      articleNoHi: 'अनुच्छेद 21',
      title: BiText('युवा मोर्चा', 'Yuva Morcha'),
      description: BiText(
        'अनुच्छेद 21: राजनीति और राष्ट्र-निर्माण में युवाओं की सक्रिय भागीदारी सुनिश्चित करने हेतु मोर्चा।',
        'Article 21: Organizational wing for youth participation in politics and nation-building.',
      ),
    ),
    MorchaArticleItem(
      articleNo: 'Article 22',
      articleNoHi: 'अनुच्छेद 22',
      title: BiText('किसान मोर्चा', 'Kisan Morcha'),
      description: BiText(
        'अनुच्छेद 22: किसानों की समस्याओं के समाधान और उनके हितों की रक्षा हेतु समर्पित मोर्चा।',
        'Article 22: Organizational wing dedicated to addressing farmers’ concerns and protecting their interests.',
      ),
    ),
  ];

  /// Complete 14 Chapters & 31 Numbered Articles (+ Oath & Founder Declaration)
  static final List<ConstitutionChapter> constitutionChapters = [
    ConstitutionChapter(
      number: 1,
      title: const BiText(
        'अध्याय 1: नाम, ध्वज और मुख्यालय (अनुच्छेद 1–4)',
        'Chapter 1: Name, Flag and Headquarters (Articles 1–4)',
      ),
      articles: [
        _pendingArticle(1, 'पार्टी का नाम', 'Name of the Party',
            'पार्टी का नाम "राष्ट्रीय परिवर्तन पार्टी (अखंड भारत)" है।',
            'The party is named "Rashtriya Parivartan Party (Akhand Bharat)".'),
        _pendingArticle(2, 'प्रतीक एवं ध्वज', 'Emblem and Flag',
            'आधिकारिक प्रतीक सफेद वृत्त में हरे पत्तों सहित लाल गुलाब व लाल-हरी गोलाकार सीमा है। ध्वज विवरण मूल दस्तावेज़ से पुष्टि हेतु लंबित है।',
            'The official emblem features a red rose with green leaves within circular red and green borders. Full flag specification is pending source document confirmation.'),
        _pendingArticle(3, 'राष्ट्रीय मुख्यालय एवं केंद्रीय कार्यालय', 'Headquarters & Central Office',
            'राष्ट्रीय मुख्यालय: लखनऊ, उत्तर प्रदेश। केंद्रीय कार्यालय: नोएडा, गौतम बुद्ध नगर, उत्तर प्रदेश।',
            'National Headquarters: Lucknow, Uttar Pradesh. Central Office: Noida, Gautam Buddha Nagar, Uttar Pradesh.'),
        _pendingArticle(4, 'कार्यक्षेत्र एवं ध्येय वाक्य', 'Jurisdiction and Motto',
            'ध्येय वाक्य: "राष्ट्र प्रथम, जनहित सर्वोपरि"। विस्तृत उपखंड मूल दस्तावेज़ से जोड़े जाने शेष हैं।',
            'Official Motto: "Nation First, Public Welfare Supreme". Detailed clauses pending full source document.'),
      ],
    ),
    ConstitutionChapter(
      number: 2,
      title: const BiText(
        'अध्याय 2: उद्देश्य (अनुच्छेद 5)',
        'Chapter 2: Objectives (Article 5)',
      ),
      articles: [
        ConstitutionArticle(
          number: 5,
          title: const BiText('घोषित उद्देश्य (10 बिंदु)', 'Declared Objectives (10 Points)'),
          body: BiText(
            article5Objectives.map((e) => e.hi).join('\n'),
            article5Objectives.map((e) => e.en).join('\n'),
          ),
          isCompleteFromSource: true,
        ),
      ],
    ),
    ConstitutionChapter(
      number: 3,
      title: const BiText(
        'अध्याय 3: संवैधानिक प्रतिबद्धता (अनुच्छेद 6)',
        'Chapter 3: Constitutional Commitment (Article 6)',
      ),
      articles: [
        _pendingArticle(6, 'संवैधानिक निष्ठा एवं प्रतिबद्धता', 'Constitutional Commitment',
            'भारत के संविधान एवं लोकतांत्रिक सिद्धांतों के प्रति निष्ठा। पूर्ण मूल हिंदी पाठ दस्तावेज़ प्राप्त होने पर अद्यतन किया जाएगा।',
            'Commitment to the Constitution of India and democratic principles. Full verbatim text pending source document.'),
      ],
    ),
    ConstitutionChapter(
      number: 4,
      title: const BiText(
        'अध्याय 4: सदस्यता (अनुच्छेद 7–10)',
        'Chapter 4: Membership (Articles 7–10)',
      ),
      articles: [
        const ConstitutionArticle(
          number: 7,
          title: BiText('सदस्यता श्रेणियाँ एवं शुल्क', 'Membership Categories & Fees'),
          body: BiText(
            '• प्राथमिक सदस्य: ₹100 वार्षिक\n• सक्रिय सदस्य: ₹500 वार्षिक\n• आजीवन सदस्य: ₹11,000',
            '• Primary Member: ₹100 annually\n• Active Member: ₹500 annually\n• Lifetime Member: ₹11,000',
          ),
          isCompleteFromSource: true,
        ),
        ConstitutionArticle(
          number: 8,
          title: const BiText('सदस्यता पात्रता', 'Membership Eligibility'),
          body: BiText(
            membershipEligibility.map((e) => '• ${e.hi}').join('\n'),
            membershipEligibility.map((e) => '• ${e.en}').join('\n'),
          ),
          isCompleteFromSource: true,
        ),
        ConstitutionArticle(
          number: 9,
          title: const BiText('सदस्यों के अधिकार', 'Membership Rights'),
          body: BiText(
            membershipRights.map((e) => '• ${e.hi}').join('\n'),
            membershipRights.map((e) => '• ${e.en}').join('\n'),
          ),
          isCompleteFromSource: true,
        ),
        ConstitutionArticle(
          number: 10,
          title: const BiText('सदस्यों के कर्तव्य', 'Membership Duties'),
          body: BiText(
            membershipDuties.map((e) => '• ${e.hi}').join('\n'),
            membershipDuties.map((e) => '• ${e.en}').join('\n'),
          ),
          isCompleteFromSource: true,
        ),
      ],
    ),
    ConstitutionChapter(
      number: 5,
      title: const BiText(
        'अध्याय 5: संगठनात्मक संरचना (अनुच्छेद 11–15)',
        'Chapter 5: Organizational Structure (Articles 11–15)',
      ),
      articles: [
        _pendingArticle(11, 'राष्ट्रीय स्तर', 'National Level',
            'राष्ट्रीय अध्यक्ष, राष्ट्रीय कार्यकारी अध्यक्ष, राष्ट्रीय महासचिव, राष्ट्रीय सचिव, राष्ट्रीय कोषाध्यक्ष, राष्ट्रीय प्रवक्ता।',
            'National President, National Working President, National General Secretary, National Secretary, National Treasurer, National Spokesperson.'),
        _pendingArticle(12, 'प्रदेश स्तर', 'State Level',
            'प्रदेश अध्यक्ष, प्रदेश महासचिव, प्रदेश सचिव, प्रदेश कोषाध्यक्ष।',
            'State President, State General Secretary, State Secretary, State Treasurer.'),
        _pendingArticle(13, 'जिला स्तर', 'District Level',
            'जिला अध्यक्ष, जिला महासचिव, जिला सचिव।',
            'District President, District General Secretary, District Secretary.'),
        _pendingArticle(14, 'विधानसभा स्तर', 'Legislative Assembly Level',
            'विधानसभा अध्यक्ष, विधानसभा प्रभारी।',
            'Assembly President, Assembly In-charge.'),
        _pendingArticle(15, 'बूथ स्तर', 'Booth Level',
            'बूथ अध्यक्ष, बूथ सचिव।',
            'Booth President, Booth Secretary.'),
      ],
    ),
    ConstitutionChapter(
      number: 6,
      title: const BiText(
        'अध्याय 6: राष्ट्रीय परिषद (अनुच्छेद 16–17)',
        'Chapter 6: National Council (Articles 16–17)',
      ),
      articles: [
        _pendingArticle(16, 'राष्ट्रीय परिषद का गठन', 'Composition of National Council',
            'संविधान की मूल प्रति से पाठ जोड़ा जाना शेष है।',
            'Pending full text from supplied constitution source document.'),
        _pendingArticle(17, 'राष्ट्रीय परिषद के अधिकार एवं बैठकें', 'Powers & Meetings of National Council',
            'संविधान की मूल प्रति से पाठ जोड़ा जाना शेष है।',
            'Pending full text from supplied constitution source document.'),
      ],
    ),
    ConstitutionChapter(
      number: 7,
      title: const BiText(
        'अध्याय 7: निर्वाचन प्रक्रिया (अनुच्छेद 18–19)',
        'Chapter 7: Election Procedure (Articles 18–19)',
      ),
      articles: [
        _pendingArticle(18, 'आंतरिक निर्वाचन प्रणाली', 'Internal Election System',
            'संविधान की मूल प्रति से पाठ जोड़ा जाना शेष है।',
            'Pending full text from supplied constitution source document.'),
        _pendingArticle(19, 'निर्वाचन अधिकारी एवं कार्यकाल', 'Election Officer & Tenure',
            'संविधान की मूल प्रति से पाठ जोड़ा जाना शेष है।',
            'Pending full text from supplied constitution source document.'),
      ],
    ),
    ConstitutionChapter(
      number: 8,
      title: const BiText(
        'अध्याय 8: महिला, युवा एवं किसान मोर्चे (अनुच्छेद 20–22)',
        'Chapter 8: Women’s, Youth & Farmers’ Wings (Articles 20–22)',
      ),
      articles: [
        ConstitutionArticle(
          number: 20,
          title: const BiText('महिला मोर्चा', 'Mahila Morcha (Women’s Wing)'),
          body: morchas[0].description,
          isCompleteFromSource: true,
        ),
        ConstitutionArticle(
          number: 21,
          title: const BiText('युवा मोर्चा', 'Yuva Morcha (Youth Wing)'),
          body: morchas[1].description,
          isCompleteFromSource: true,
        ),
        ConstitutionArticle(
          number: 22,
          title: const BiText('किसान मोर्चा', 'Kisan Morcha (Farmers’ Wing)'),
          body: morchas[2].description,
          isCompleteFromSource: true,
        ),
      ],
    ),
    ConstitutionChapter(
      number: 9,
      title: const BiText(
        'अध्याय 9: वित्तीय प्रबंधन (अनुच्छेद 23–25)',
        'Chapter 9: Financial Management (Articles 23–25)',
      ),
      articles: [
        _pendingArticle(23, 'पार्टी कोष एवं आय के स्रोत', 'Party Fund & Income Sources',
            'संविधान की मूल प्रति से पाठ जोड़ा जाना शेष है।',
            'Pending full text from supplied constitution source document.'),
        _pendingArticle(24, 'लेखा-जोखा एवं अंकेक्षण', 'Accounts & Audit',
            'संविधान की मूल प्रति से पाठ जोड़ा जाना शेष है।',
            'Pending full text from supplied constitution source document.'),
        _pendingArticle(25, 'व्यय एवं वित्तीय नियंत्रण', 'Expenditure & Financial Control',
            'संविधान की मूल प्रति से पाठ जोड़ा जाना शेष है।',
            'Pending full text from supplied constitution source document.'),
      ],
    ),
    ConstitutionChapter(
      number: 10,
      title: const BiText(
        'अध्याय 10: अनुशासन (अनुच्छेद 26–27)',
        'Chapter 10: Discipline (Articles 26–27)',
      ),
      articles: [
        _pendingArticle(26, 'आचार संहिता एवं अनुशासनात्मक नियम', 'Code of Conduct & Discipline',
            'संविधान की मूल प्रति से पाठ जोड़ा जाना शेष है।',
            'Pending full text from supplied constitution source document.'),
        _pendingArticle(27, 'अनुशासनात्मक कार्यवाही एवं अपील', 'Disciplinary Action & Appeal',
            'संविधान की मूल प्रति से पाठ जोड़ा जाना शेष है।',
            'Pending full text from supplied constitution source document.'),
      ],
    ),
    ConstitutionChapter(
      number: 11,
      title: const BiText(
        'अध्याय 11: प्रत्याशी चयन (अनुच्छेद 28–29)',
        'Chapter 11: Candidate Selection (Articles 28–29)',
      ),
      articles: [
        _pendingArticle(28, 'प्रत्याशी चयन समिति', 'Candidate Selection Committee',
            'संविधान की मूल प्रति से पाठ जोड़ा जाना शेष है।',
            'Pending full text from supplied constitution source document.'),
        _pendingArticle(29, 'प्रत्याशी चयन के मानदंड', 'Candidate Selection Criteria',
            'संविधान की मूल प्रति से पाठ जोड़ा जाना शेष है।',
            'Pending full text from supplied constitution source document.'),
      ],
    ),
    ConstitutionChapter(
      number: 12,
      title: const BiText(
        'अध्याय 12: संविधान संशोधन (अनुच्छेद 30)',
        'Chapter 12: Constitutional Amendment (Article 30)',
      ),
      articles: [
        _pendingArticle(30, 'संशोधन की प्रक्रिया', 'Amendment Procedure',
            'संविधान की मूल प्रति से पाठ जोड़ा जाना शेष है।',
            'Pending full text from supplied constitution source document.'),
      ],
    ),
    ConstitutionChapter(
      number: 13,
      title: const BiText(
        'अध्याय 13: पार्टी का विघटन (अनुच्छेद 31)',
        'Chapter 13: Dissolution of the Party (Article 31)',
      ),
      articles: [
        _pendingArticle(31, 'विघटन एवं परिसंपत्ति व्यवस्था', 'Dissolution & Asset Disposition',
            'संविधान की मूल प्रति से पाठ जोड़ा जाना शेष है।',
            'Pending full text from supplied constitution source document.'),
      ],
    ),
    ConstitutionChapter(
      number: 14,
      title: const BiText(
        'अध्याय 14: शपथ एवं संस्थापक घोषणा',
        'Chapter 14: Oath and Founder Declaration',
      ),
      articles: [
        _pendingArticle(0, 'सदस्यता शपथ एवं संस्थापक घोषणा (श्री अनेंद्र कुमार सिंह)',
            'Membership Oath & Founder Declaration (Shri Anendra Kumar Singh)',
            'संस्थापक: श्री अनेंद्र कुमार सिंह। शपथ एवं घोषणा का पूर्ण मूल पाठ दस्तावेज़ प्राप्त होने पर जोड़ा जाएगा।',
            'Founder: Shri Anendra Kumar Singh. Full verbatim oath and founder declaration pending source document.'),
      ],
    ),
  ];

  static ConstitutionArticle _pendingArticle(
    int number,
    String titleHi,
    String titleEn,
    String bodyHi,
    String bodyEn,
  ) {
    return ConstitutionArticle(
      number: number,
      title: BiText(titleHi, titleEn),
      body: BiText(bodyHi, bodyEn),
      isCompleteFromSource: false,
    );
  }
}

class ProposedLevelItem {
  const ProposedLevelItem({
    required this.level,
    required this.note,
    required this.confirmed,
  });

  final BiText level;
  final BiText note;
  final bool confirmed;
}

class MorchaArticleItem {
  const MorchaArticleItem({
    required this.articleNo,
    required this.articleNoHi,
    required this.title,
    required this.description,
  });

  final String articleNo;
  final String articleNoHi;
  final BiText title;
  final BiText description;
}

class ConstitutionChapter {
  const ConstitutionChapter({
    required this.number,
    required this.title,
    required this.articles,
  });

  final int number;
  final BiText title;
  final List<ConstitutionArticle> articles;
}

class ConstitutionArticle {
  const ConstitutionArticle({
    required this.number,
    required this.title,
    required this.body,
    required this.isCompleteFromSource,
  });

  /// 0 for Oath & Founder Declaration; 1..31 for numbered articles.
  final int number;
  final BiText title;
  final BiText body;
  final bool isCompleteFromSource;
}

class JourneyMilestone {
  const JourneyMilestone({
    required this.year,
    required this.title,
    required this.description,
  });

  final String year;
  final BiText title;
  final BiText description;
}

