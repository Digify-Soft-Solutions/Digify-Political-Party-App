import '../localization/app_strings.dart';

class DemoData {
  DemoData._();

  static const DemoMemberProfile memberProfile = DemoMemberProfile(
    nameHi: 'आरव शर्मा (डेमो सदस्य)',
    nameEn: 'Aarav Sharma (Demo)',
    membershipId: 'RPP-DEMO-2026-0418',
    tierHi: 'सक्रिय सदस्य (Active Member)',
    tierEn: 'Active Member',
    annualFeeHi: '₹500 / वर्ष',
    annualFeeEn: '₹500 / year',
    validUntil: '31 Mar 2027 (Demo)',
    joinedDate: '01 Apr 2026 (Demo)',
    mobile: '+91 98XXX XX418',
    email: 'demo.member@rpp-demo.example',
    stateHi: 'राजस्थान (डेमो)',
    stateEn: 'Rajasthan (Demo)',
    districtHi: 'जयपुर (डेमो)',
    districtEn: 'Jaipur (Demo)',
    assemblyHi: 'जयपुर मध्य विधानसभा (डेमो)',
    assemblyEn: 'Jaipur Central Assembly (Demo)',
    boothHi: 'बूथ क्रमांक 104 (डेमो)',
    boothEn: 'Booth #104 (Demo)',
  );

  static const List<HeroBannerDemo> heroBanners = [
    HeroBannerDemo(
      tag: BiText('आधिकारिक राष्ट्रीय पोर्टल', 'OFFICIAL NATIONAL PORTAL'),
      title: BiText(
        'राष्ट्रीय परिवर्तन पार्टी (अखंड भारत)',
        'Rashtriya Parivartan Party (Akhand Bharat)',
      ),
      subtitle: BiText(
        'राष्ट्रीय अध्यक्ष श्री अनेंद्र कुमार सिंह के नेतृत्व में',
        'Led by National President Shri Anendra Kumar Singh',
      ),
      imageAsset: 'assets/images/president_banner.jpg',
    ),
    HeroBannerDemo(
      tag: BiText('सदस्यता अभियान 2026', 'MEMBERSHIP DRIVE 2026'),
      title: BiText(
        'संगठन से जुड़ें,\nपरिवर्तन का हिस्सा बनें',
        'Join the Organization,\nBe Part of the Change',
      ),
      subtitle: BiText(
        'प्राथमिक (₹100), सक्रिय (₹500) एवं आजीवन (₹11,000) सदस्यता',
        'Primary (₹100), Active (₹500) & Lifetime (₹11,000) Membership',
      ),
    ),
    HeroBannerDemo(
      tag: BiText('राष्ट्र हित • जन हित', 'RASHTRA HIT • JAN HIT'),
      title: BiText(
        'सामाजिक न्याय एवं\nसमृद्ध भारत का संकल्प',
        'Samajik Nyay &\nSamriddh Bharat Pledge',
      ),
      subtitle: BiText(
        'राष्ट्रीय से बूथ स्तर तक 5-स्तरीय संगठनात्मक ढाँचा',
        '5-Tier Structured Leadership from National to Booth Level',
      ),
    ),
  ];

  static const List<SpotlightCardDemo> spotlights = [
    SpotlightCardDemo(
      badge: BiText('राष्ट्रीय अध्यक्ष', 'NATIONAL PRESIDENT'),
      title: BiText('श्री अनेंद्र कुमार सिंह', 'Shri Anendra Kumar Singh'),
      cta: BiText('और पढ़ें', 'READ MORE'),
      imageAsset: 'assets/images/president_portrait.jpg',
    ),
    SpotlightCardDemo(
      badge: BiText('संविधान एवं विज़न', 'CONSTITUTION & VISION'),
      title: BiText('पार्टी संविधान एवं संगठनात्मक नियम', 'Party Constitution & Governance Rules'),
      cta: BiText('दस्तावेज़ देखें', 'VIEW DOCUMENT'),
    ),
  ];

  static const List<VideoItemDemo> videos = [
    VideoItemDemo(
      id: 'VID-01',
      category: 'Events',
      categoryHi: 'कार्यक्रम',
      title: BiText(
        'राष्ट्रीय संगठन संवाद एवं जन-कल्याण सम्मेलन (डेमो)',
        'National Organization Dialogue & Public Welfare Meet (Demo)',
      ),
      duration: '12:40',
      date: '06 Dec 2026',
      isLive: false,
    ),
    VideoItemDemo(
      id: 'VID-02',
      category: 'Press Meets',
      categoryHi: 'प्रेस वार्ता',
      title: BiText(
        'जनहित नीतियों एवं बूथ अभियान पर विशेष प्रेस ब्रीफिंग (डेमो)',
        'Special Press Briefing on Public Welfare & Booth Drive (Demo)',
      ),
      duration: '08:15',
      date: '04 Dec 2026',
      isLive: false,
    ),
    VideoItemDemo(
      id: 'VID-03',
      category: 'Leaders',
      categoryHi: 'नेतृत्व',
      title: BiText(
        'राष्ट्र प्रथम, जनहित सर्वोपरि — विशेष संदेश (डेमो)',
        'Nation First, Public Welfare Supreme — Keynote Message (Demo)',
      ),
      duration: '05:30',
      date: '01 Dec 2026',
      isLive: false,
    ),
    VideoItemDemo(
      id: 'VID-04',
      category: 'Outreach',
      categoryHi: 'जनसंपर्क',
      title: BiText(
        'किसान एवं युवा संवाद कार्यक्रम झलकियाँ (डेमो)',
        'Farmers & Youth Dialogue Program Highlights (Demo)',
      ),
      duration: '04:22',
      date: '26 Nov 2026',
      isLive: false,
    ),
  ];

  static const List<MembershipTierDemo> membershipTiers = [
    MembershipTierDemo(
      id: 'primary',
      title: BiText('प्राथमिक सदस्य', 'Primary Member'),
      fee: BiText('₹100 वार्षिक', '₹100 annually'),
      validity: BiText('1 वर्ष की वैधता (डेमो)', '1-Year Validity (Demo)'),
      summary: BiText(
        'पार्टी की विचारधारा से जुड़ने वाले प्रत्येक नागरिक के लिए प्रारंभिक सदस्यता।',
        'Foundational membership for citizens joining the party’s mission and public initiatives.',
      ),
      benefits: [
        BiText('डिजिटल सदस्यता पहचान पत्र (डेमो)', 'Digital Membership ID Card (Demo)'),
        BiText('आधिकारिक सूचनाएँ एवं परिपत्र', 'Official Announcements & Circulars'),
        BiText('बूथ एवं विधानसभा कार्यक्रमों में सहभागिता', 'Booth & Assembly Program Participation'),
      ],
      isCurrentDemo: false,
    ),
    MembershipTierDemo(
      id: 'active',
      title: BiText('सक्रिय सदस्य', 'Active Member'),
      fee: BiText('₹500 वार्षिक', '₹500 annually'),
      validity: BiText('1 वर्ष की वैधता (डेमो)', '1-Year Validity (Demo)'),
      summary: BiText(
        'संगठन निर्माण, जनसंपर्क और सक्रिय कार्यकारिणी गतिविधियों के लिए।',
        'For dedicated workers participating in organizational outreach and constituency activities.',
      ),
      benefits: [
        BiText('प्राथमिक सदस्यता के सभी लाभ', 'All Primary Member benefits'),
        BiText('सक्रिय सदस्यता प्रमाण-पत्र पूर्वावलोकन (डेमो)', 'Active Membership Certificate Preview (Demo)'),
        BiText('विभाग एवं समिति बैठकों की सूचनाएँ', 'Department & Committee Meeting Updates'),
      ],
      isCurrentDemo: true,
    ),
    MembershipTierDemo(
      id: 'lifetime',
      title: BiText('आजीवन सदस्य', 'Lifetime Member'),
      fee: BiText('₹11,000 एकमुश्त', '₹11,000 one-time'),
      validity: BiText('आजीवन वैधता (डेमो)', 'Lifetime Validity (Demo)'),
      summary: BiText(
        'दीर्घकालिक राष्ट्र निर्माण और पार्टी के स्थायी संस्थागत सहयोग के लिए।',
        'Long-term institutional support toward nation-building and party initiatives.',
      ),
      benefits: [
        BiText('आजीवन डिजिटल एवं प्रिंटेबल प्रमाण-पत्र (डेमो)', 'Lifetime Digital & Printable Certificate (Demo)'),
        BiText('राष्ट्रीय परिषद व विशेष सम्मेलनों की जानकारी', 'National Council & Special Convention Updates'),
        BiText('आधिकारिक संविधान एवं दस्तावेज़ संग्रह तक पूर्ण पहुँच', 'Full Access to Constitution & Document Archive'),
      ],
      isCurrentDemo: false,
    ),
  ];

  static const List<OrgLevelDemo> orgHierarchy = [
    OrgLevelDemo(
      id: 'national',
      levelName: BiText('1. राष्ट्रीय स्तर', '1. National Level'),
      subtitle: BiText('केंद्रीय नेतृत्व एवं नीति निर्माण', 'Central Leadership & Policy Direction'),
      roles: [
        BiText('राष्ट्रीय अध्यक्ष', 'National President'),
        BiText('राष्ट्रीय कार्यकारी अध्यक्ष', 'National Working President'),
        BiText('राष्ट्रीय महासचिव', 'National General Secretary'),
        BiText('राष्ट्रीय सचिव', 'National Secretary'),
        BiText('राष्ट्रीय कोषाध्यक्ष', 'National Treasurer'),
        BiText('राष्ट्रीय प्रवक्ता', 'National Spokesperson'),
      ],
    ),
    OrgLevelDemo(
      id: 'state',
      levelName: BiText('2. प्रदेश स्तर', '2. State Level'),
      subtitle: BiText('राज्य स्तरीय संगठन एवं समन्वय', 'State-Level Organization & Coordination'),
      roles: [
        BiText('प्रदेश अध्यक्ष', 'State President'),
        BiText('प्रदेश महासचिव', 'State General Secretary'),
        BiText('प्रदेश सचिव', 'State Secretary'),
        BiText('प्रदेश कोषाध्यक्ष', 'State Treasurer'),
      ],
    ),
    OrgLevelDemo(
      id: 'district',
      levelName: BiText('3. जिला स्तर', '3. District Level'),
      subtitle: BiText('जिला कार्यकारिणी एवं जनसंपर्क', 'District Executive & Outreach'),
      roles: [
        BiText('जिला अध्यक्ष', 'District President'),
        BiText('जिला महासचिव', 'District General Secretary'),
        BiText('जिला सचिव', 'District Secretary'),
      ],
    ),
    OrgLevelDemo(
      id: 'assembly',
      levelName: BiText('4. विधानसभा स्तर', '4. Legislative Assembly Level'),
      subtitle: BiText('विधानसभा क्षेत्र प्रबंधन', 'Constituency Management & Programs'),
      roles: [
        BiText('विधानसभा अध्यक्ष', 'Assembly President'),
        BiText('विधानसभा प्रभारी', 'Assembly In-charge'),
      ],
    ),
    OrgLevelDemo(
      id: 'booth',
      levelName: BiText('5. बूथ स्तर', '5. Booth Level'),
      subtitle: BiText('जमीनी स्तर पर मतदाता एवं सदस्य संपर्क', 'Grassroots Citizen & Member Connect'),
      roles: [
        BiText('बूथ अध्यक्ष', 'Booth President'),
        BiText('बूथ सचिव', 'Booth Secretary'),
      ],
    ),
  ];

  static const List<DepartmentDemo> departments = [
    DepartmentDemo(
      id: 'membership',
      title: BiText('सदस्यता विभाग', 'Membership Department'),
      summary: BiText(
        'प्राथमिक, सक्रिय एवं आजीवन सदस्यता अभिलेखों और सत्यापन प्रक्रिया की संरचना।',
        'Structure for primary, active, and lifetime membership records and verification.',
      ),
      category: BiText('संगठन', 'Core'),
    ),
    DepartmentDemo(
      id: 'organization',
      title: BiText('संगठन विभाग', 'Organizational Department'),
      summary: BiText(
        'राष्ट्रीय से लेकर बूथ स्तर तक संगठनात्मक इकाइयों का समन्वय।',
        'Coordination across National, State, District, Assembly, and Booth units.',
      ),
      category: BiText('संगठन', 'Core'),
    ),
    DepartmentDemo(
      id: 'national_council',
      title: BiText('राष्ट्रीय परिषद', 'National Council'),
      summary: BiText(
        'प्रमुख नीतिगत प्रस्तावों एवं राष्ट्रीय कार्यकारिणी के निर्णयों का मंच।',
        'Forum for key policy resolutions and national executive deliberations.',
      ),
      category: BiText('परिषद', 'Governance'),
    ),
    DepartmentDemo(
      id: 'internal_election',
      title: BiText('आंतरिक निर्वाचन विभाग', 'Internal Election Department'),
      summary: BiText(
        'पार्टी संविधान के अनुसार आंतरिक संगठनात्मक चुनावों की रूपरेखा।',
        'Framework for internal organizational elections per the party constitution.',
      ),
      category: BiText('शासन', 'Governance'),
    ),
    DepartmentDemo(
      id: 'womens_wing',
      title: BiText('महिला मोर्चा', "Women's Wing"),
      summary: BiText(
        'महिला सशक्तिकरण, नेतृत्व विकास एवं सामाजिक भागीदारी कार्यक्रम।',
        'Women empowerment, leadership development, and community participation.',
      ),
      category: BiText('मोर्चा', 'Wing'),
    ),
    DepartmentDemo(
      id: 'youth_wing',
      title: BiText('युवा मोर्चा', 'Youth Wing'),
      summary: BiText(
        'युवा संवाद, कौशल विकास, शिक्षा और राष्ट्र-निर्माण पहल।',
        'Youth outreach, skill development, education, and nation-building initiatives.',
      ),
      category: BiText('मोर्चा', 'Wing'),
    ),
    DepartmentDemo(
      id: 'farmers_wing',
      title: BiText('किसान मोर्चा', "Farmers' Wing"),
      summary: BiText(
        'कृषि कल्याण, ग्रामीण विकास और किसान संवाद कार्यक्रम।',
        'Agricultural welfare, rural development, and farmer dialogue programs.',
      ),
      category: BiText('मोर्चा', 'Wing'),
    ),
    DepartmentDemo(
      id: 'finance',
      title: BiText('वित्त विभाग', 'Finance Department'),
      summary: BiText(
        'पारदर्शी लेखा-जोखा, सदस्यता रसीद अभिलेख एवं वित्तीय अनुपालन।',
        'Transparent accounting, membership receipt records, and financial compliance.',
      ),
      category: BiText('प्रशासन', 'Admin'),
    ),
    DepartmentDemo(
      id: 'disciplinary',
      title: BiText('अनुशासन विभाग', 'Disciplinary Department'),
      summary: BiText(
        'पार्टी आचार संहिता और संगठनात्मक अनुशासन मानकों का संरक्षण।',
        'Upholding the party code of conduct and organizational discipline.',
      ),
      category: BiText('शासन', 'Governance'),
    ),
    DepartmentDemo(
      id: 'candidate_selection',
      title: BiText('प्रत्याशी चयन समिति', 'Candidate Selection Committee'),
      summary: BiText(
        'निर्वाचन क्षेत्रों के लिए योग्य जनप्रतिनिधियों के मूल्यांकन की संरचना।',
        'Structured evaluation framework for prospective public representatives.',
      ),
      category: BiText('समिति', 'Committee'),
    ),
    DepartmentDemo(
      id: 'info_docs',
      title: BiText('सूचना एवं दस्तावेज़ विभाग', 'Information & Document Department'),
      summary: BiText(
        'आधिकारिक परिपत्र, संविधान प्रतियाँ और सार्वजनिक दस्तावेज़ प्रबंधन।',
        'Official circulars, constitution copies, and public document repository.',
      ),
      category: BiText('प्रशासन', 'Admin'),
    ),
    DepartmentDemo(
      id: 'tech_admin',
      title: BiText('तकनीकी प्रशासन', 'Technical Administration'),
      summary: BiText(
        'डिजिटल प्लेटफॉर्म, डेटा सुरक्षा और तकनीकी प्रणाली संचालन।',
        'Digital platform stewardship, data security, and technical operations.',
      ),
      category: BiText('प्रशासन', 'Admin'),
    ),
  ];

  static const List<AnnouncementDemo> announcements = [
    AnnouncementDemo(
      id: 'ANN-DEMO-01',
      title: BiText(
        'संगठन विस्तार एवं बूथ सशक्तिकरण अभियान (डेमो)',
        'Organizational Expansion & Booth Strengthening Drive (Demo)',
      ),
      date: '06 Dec 2026',
      tag: BiText('प्रेस विज्ञप्ति', 'PRESS RELEASE'),
      summary: BiText(
        'सभी प्रदेश एवं जिला इकाइयों के लिए आगामी जनसंपर्क कार्यक्रम की रूपरेखा जारी की गई है।',
        'Outline for the upcoming public outreach program has been shared for state and district units.',
      ),
    ),
    AnnouncementDemo(
      id: 'ANN-DEMO-02',
      title: BiText(
        'वार्षिक सदस्यता नवीनीकरण सूचना (डेमो)',
        'Annual Membership Renewal Notice (Demo)',
      ),
      date: '02 Dec 2026',
      tag: BiText('सदस्यता', 'MEMBERSHIP'),
      summary: BiText(
        'सदस्य अपने डिजिटल सदस्यता रिकॉर्ड और रसीद इतिहास का पूर्वावलोकन इस पोर्टल में देख सकते हैं।',
        'Members can preview their digital membership record and receipt history in this portal.',
      ),
    ),
    AnnouncementDemo(
      id: 'ANN-DEMO-03',
      title: BiText(
        'संविधान पुस्तिका (संस्करण 2026) उपलब्ध (डेमो)',
        'Party Constitution Booklet (2026 Edition) Available (Demo)',
      ),
      date: '28 Nov 2026',
      tag: BiText('दस्तावेज़', 'DOCUMENT'),
      summary: BiText(
        'राष्ट्रीय परिवर्तन पार्टी (अखंड भारत) का आधिकारिक संविधान दस्तावेज़ केंद्र में पढ़ा जा सकता है।',
        'The official constitution is available in the Documents & Literature section.',
      ),
    ),
  ];

  static const List<DocumentDemo> documents = [
    DocumentDemo(
      id: 'DOC-01',
      title: BiText('पार्टी संविधान — पूर्ण पाठ (डेमो)', 'Party Constitution — Full Text (Demo)'),
      category: BiText('संविधान', 'Constitution'),
      size: '1.8 MB • PDF (Demo)',
      updated: 'Dec 2026',
    ),
    DocumentDemo(
      id: 'DOC-02',
      title: BiText('संगठनात्मक संरचना नियमावली (डेमो)', 'Organizational Structure Manual (Demo)'),
      category: BiText('संगठन', 'Organization'),
      size: '940 KB • PDF (Demo)',
      updated: 'Nov 2026',
    ),
    DocumentDemo(
      id: 'DOC-03',
      title: BiText('सदस्यता आचार संहिता (डेमो)', 'Membership Code of Conduct (Demo)'),
      category: BiText('दिशानिर्देश', 'Guidelines'),
      size: '620 KB • PDF (Demo)',
      updated: 'Nov 2026',
    ),
    DocumentDemo(
      id: 'DOC-04',
      title: BiText('आंतरिक निर्वाचन नियम पुस्तिका (डेमो)', 'Internal Election Rulebook (Demo)'),
      category: BiText('निर्वाचन', 'Election'),
      size: '1.1 MB • PDF (Demo)',
      updated: 'Oct 2026',
    ),
  ];

  static const List<MeetingEventDemo> events = [
    MeetingEventDemo(
      title: BiText('राष्ट्रीय कार्यकारिणी समीक्षा बैठक (डेमो)', 'National Executive Review Meeting (Demo)'),
      date: '14 Dec 2026 • 11:00 AM',
      location: BiText('नई दिल्ली / लाइव (डेमो)', 'New Delhi / Live (Demo)'),
      status: BiText('आगामी', 'Upcoming'),
    ),
    MeetingEventDemo(
      title: BiText('प्रदेश संगठन समन्वय सम्मेलन (डेमो)', 'State Organization Coordination Meet (Demo)'),
      date: '21 Dec 2026 • 10:30 AM',
      location: BiText('जयपुर संभाग (डेमो)', 'Jaipur Division (Demo)'),
      status: BiText('निर्धारित', 'Scheduled'),
    ),
    MeetingEventDemo(
      title: BiText('किसान एवं युवा संवाद कार्यक्रम (डेमो)', 'Farmers & Youth Dialogue Program (Demo)'),
      date: '28 Dec 2026 • 04:00 PM',
      location: BiText('जिला केंद्र (डेमो)', 'District Centre (Demo)'),
      status: BiText('निर्धारित', 'Scheduled'),
    ),
  ];

  static const List<ReceiptDemo> receipts = [
    ReceiptDemo(
      receiptNo: 'RCPT-DEMO-2026-8841',
      title: BiText('सक्रिय सदस्यता शुल्क (डेमो)', 'Active Membership Fee (Demo)'),
      amount: '₹500.00',
      date: '01 Apr 2026',
      mode: 'UPI (Demo Preview)',
    ),
    ReceiptDemo(
      receiptNo: 'RCPT-DEMO-2025-3120',
      title: BiText('प्राथमिक सदस्यता शुल्क (डेमो)', 'Primary Membership Fee (Demo)'),
      amount: '₹100.00',
      date: '15 Mar 2025',
      mode: 'Card (Demo Preview)',
    ),
  ];

  static const List<NotificationDemo> notifications = [
    NotificationDemo(
      title: BiText('डिजिटल सदस्यता कार्ड पूर्वावलोकन तैयार है (डेमो)', 'Digital ID Card Preview Ready (Demo)'),
      body: BiText(
        'आपका प्रदर्शन डिजिटल सदस्यता पहचान पत्र अब My RPP अनुभाग में उपलब्ध है।',
        'Your demonstration digital membership ID card is ready in the My RPP tab.',
      ),
      time: '10m ago',
      unread: true,
    ),
    NotificationDemo(
      title: BiText('नई प्रेस विज्ञप्ति प्रकाशित (डेमो)', 'New Press Release Published (Demo)'),
      body: BiText(
        'बूथ सशक्तिकरण अभियान 2026 का संक्षिप्त परिपत्र देखें।',
        'View the summary circular for Booth Strengthening Drive 2026.',
      ),
      time: '2h ago',
      unread: true,
    ),
  ];
}

class DemoMemberProfile {
  const DemoMemberProfile({
    required this.nameHi,
    required this.nameEn,
    required this.membershipId,
    required this.tierHi,
    required this.tierEn,
    required this.annualFeeHi,
    required this.annualFeeEn,
    required this.validUntil,
    required this.joinedDate,
    required this.mobile,
    required this.email,
    required this.stateHi,
    required this.stateEn,
    required this.districtHi,
    required this.districtEn,
    required this.assemblyHi,
    required this.assemblyEn,
    required this.boothHi,
    required this.boothEn,
  });

  final String nameHi;
  final String nameEn;
  final String membershipId;
  final String tierHi;
  final String tierEn;
  final String annualFeeHi;
  final String annualFeeEn;
  final String validUntil;
  final String joinedDate;
  final String mobile;
  final String email;
  final String stateHi;
  final String stateEn;
  final String districtHi;
  final String districtEn;
  final String assemblyHi;
  final String assemblyEn;
  final String boothHi;
  final String boothEn;
}

class HeroBannerDemo {
  const HeroBannerDemo({
    required this.tag,
    required this.title,
    required this.subtitle,
    this.imageAsset,
  });

  final BiText tag;
  final BiText title;
  final BiText subtitle;
  final String? imageAsset;
}

class SpotlightCardDemo {
  const SpotlightCardDemo({
    required this.badge,
    required this.title,
    required this.cta,
    this.imageAsset,
  });

  final BiText badge;
  final BiText title;
  final BiText cta;
  final String? imageAsset;
}

class VideoItemDemo {
  const VideoItemDemo({
    required this.id,
    required this.category,
    required this.categoryHi,
    required this.title,
    required this.duration,
    required this.date,
    required this.isLive,
  });

  final String id;
  final String category;
  final String categoryHi;
  final BiText title;
  final String duration;
  final String date;
  final bool isLive;
}

class MembershipTierDemo {
  const MembershipTierDemo({
    required this.id,
    required this.title,
    required this.fee,
    required this.validity,
    required this.summary,
    required this.benefits,
    required this.isCurrentDemo,
  });

  final String id;
  final BiText title;
  final BiText fee;
  final BiText validity;
  final BiText summary;
  final List<BiText> benefits;
  final bool isCurrentDemo;
}

class OrgLevelDemo {
  const OrgLevelDemo({
    required this.id,
    required this.levelName,
    required this.subtitle,
    required this.roles,
  });

  final String id;
  final BiText levelName;
  final BiText subtitle;
  final List<BiText> roles;
}

class DepartmentDemo {
  const DepartmentDemo({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
  });

  final String id;
  final BiText title;
  final BiText summary;
  final BiText category;
}

class AnnouncementDemo {
  const AnnouncementDemo({
    required this.id,
    required this.title,
    required this.date,
    required this.tag,
    required this.summary,
  });

  final String id;
  final BiText title;
  final String date;
  final BiText tag;
  final BiText summary;
}

class DocumentDemo {
  const DocumentDemo({
    required this.id,
    required this.title,
    required this.category,
    required this.size,
    required this.updated,
  });

  final String id;
  final BiText title;
  final BiText category;
  final String size;
  final String updated;
}

class MeetingEventDemo {
  const MeetingEventDemo({
    required this.title,
    required this.date,
    required this.location,
    required this.status,
  });

  final BiText title;
  final String date;
  final BiText location;
  final BiText status;
}

class ReceiptDemo {
  const ReceiptDemo({
    required this.receiptNo,
    required this.title,
    required this.amount,
    required this.date,
    required this.mode,
  });

  final String receiptNo;
  final BiText title;
  final String amount;
  final String date;
  final String mode;
}

class NotificationDemo {
  const NotificationDemo({
    required this.title,
    required this.body,
    required this.time,
    required this.unread,
  });

  final BiText title;
  final BiText body;
  final String time;
  final bool unread;
}

