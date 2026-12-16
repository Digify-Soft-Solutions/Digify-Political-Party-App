import {
  BannerPlacementOption,
  DemoBannerPlacementRecord,
  DemoOfficeRecord,
  FeedbackItem,
  HierarchyLevelConfig,
  HierarchyLevelKey,
  MobileApprovalSubmission,
  OrgAnalyticsFilter,
  OrgUnitNode,
  OrgUnitSummary,
  Phase1Repository,
} from "@/types/phase1Demo";

export const CONFIGURABLE_HIERARCHY_LEVELS: HierarchyLevelConfig[] = [
  { key: "national", label: "National", labelHi: "राष्ट्रीय", enabled: true },
  { key: "zone", label: "Zone", labelHi: "ज़ोन", enabled: true },
  { key: "state", label: "State", labelHi: "प्रदेश", enabled: true },
  { key: "division", label: "Division", labelHi: "संभाग", enabled: true },
  { key: "district", label: "District", labelHi: "जिला", enabled: true },
  { key: "block", label: "Block", labelHi: "ब्लॉक", enabled: true },
  { key: "gram_panchayat", label: "Gram Panchayat", labelHi: "ग्राम पंचायत", enabled: true },
  { key: "tehsil", label: "Tehsil (Future)", labelHi: "तहसील", enabled: false },
  { key: "booth", label: "Booth (Future)", labelHi: "बूथ", enabled: false },
];

export const DEMO_ORG_UNITS: OrgUnitNode[] = [
  { id: "nat-in", nameEn: "India (National)", nameHi: "भारत (राष्ट्रीय)", level: "national", parentId: null },
  // Zones
  { id: "zone-north", nameEn: "North Zone", nameHi: "उत्तर ज़ोन", level: "zone", parentId: "nat-in" },
  { id: "zone-west", nameEn: "West Zone", nameHi: "पश्चिम ज़ोन", level: "zone", parentId: "nat-in" },
  { id: "zone-central", nameEn: "Central Zone", nameHi: "मध्य ज़ोन", level: "zone", parentId: "nat-in" },
  // States
  { id: "st-up", nameEn: "Uttar Pradesh", nameHi: "उत्तर प्रदेश", level: "state", parentId: "zone-north" },
  { id: "st-dl", nameEn: "Delhi", nameHi: "दिल्ली", level: "state", parentId: "zone-north" },
  { id: "st-rj", nameEn: "Rajasthan", nameHi: "राजस्थान", level: "state", parentId: "zone-west" },
  { id: "st-mp", nameEn: "Madhya Pradesh", nameHi: "मध्य प्रदेश", level: "state", parentId: "zone-central" },
  // Divisions
  { id: "div-lko", nameEn: "Lucknow Division", nameHi: "लखनऊ संभाग", level: "division", parentId: "st-up" },
  { id: "div-jpr", nameEn: "Jaipur Division", nameHi: "जयपुर संभाग", level: "division", parentId: "st-rj" },
  { id: "div-bpl", nameEn: "Bhopal Division", nameHi: "भोपाल संभाग", level: "division", parentId: "st-mp" },
  { id: "div-dl-c", nameEn: "Central Delhi Division", nameHi: "मध्य दिल्ली संभाग", level: "division", parentId: "st-dl" },
  // Districts
  { id: "dist-lko", nameEn: "Lucknow", nameHi: "लखनऊ", level: "district", parentId: "div-lko" },
  { id: "dist-bar", nameEn: "Barabanki", nameHi: "बाराबंकी", level: "district", parentId: "div-lko" },
  { id: "dist-jpr", nameEn: "Jaipur", nameHi: "जयपुर", level: "district", parentId: "div-jpr" },
  { id: "dist-bpl", nameEn: "Bhopal", nameHi: "भोपाल", level: "district", parentId: "div-bpl" },
  { id: "dist-nd", nameEn: "New Delhi", nameHi: "नई दिल्ली", level: "district", parentId: "div-dl-c" },
  // Blocks
  { id: "blk-mohanlal", nameEn: "Mohanlalganj Block", nameHi: "मोहनलालगंज ब्लॉक", level: "block", parentId: "dist-lko" },
  { id: "blk-sanganer", nameEn: "Sanganer Block", nameHi: "सांगानेर ब्लॉक", level: "block", parentId: "dist-jpr" },
  { id: "blk-berasia", nameEn: "Berasia Block", nameHi: "बैरसिया ब्लॉक", level: "block", parentId: "dist-bpl" },
  // Gram Panchayats
  { id: "gp-kalli", nameEn: "Kalli Paschim GP", nameHi: "कल्ली पश्चिम ग्राम पंचायत", level: "gram_panchayat", parentId: "blk-mohanlal" },
  { id: "gp-muhana", nameEn: "Muhana GP", nameHi: "मुहाना ग्राम पंचायत", level: "gram_panchayat", parentId: "blk-sanganer" },
  { id: "gp-dhamarra", nameEn: "Dhamarra GP", nameHi: "धमर्रा ग्राम पंचायत", level: "gram_panchayat", parentId: "blk-berasia" },
];

interface LeafMetric {
  unitId: string;
  maleMembers: number;
  femaleMembers: number;
  maleBearers: number;
  femaleBearers: number;
  maleFunds: number;
  femaleFunds: number;
}

// Synthetic demonstration leaf metrics (isolated — never presented as live production figures)
const DEMO_LEAF_METRICS: LeafMetric[] = [
  { unitId: "gp-kalli", maleMembers: 420, femaleMembers: 265, maleBearers: 24, femaleBearers: 14, maleFunds: 148000, femaleFunds: 76000 },
  { unitId: "dist-bar", maleMembers: 310, femaleMembers: 190, maleBearers: 18, femaleBearers: 11, maleFunds: 95000, femaleFunds: 42000 },
  { unitId: "gp-muhana", maleMembers: 385, femaleMembers: 240, maleBearers: 22, femaleBearers: 15, maleFunds: 132000, femaleFunds: 68500 },
  { unitId: "gp-dhamarra", maleMembers: 270, femaleMembers: 165, maleBearers: 16, femaleBearers: 10, maleFunds: 84000, femaleFunds: 39000 },
  { unitId: "dist-nd", maleMembers: 295, femaleMembers: 210, maleBearers: 19, femaleBearers: 13, maleFunds: 164000, femaleFunds: 82000 },
];

function collectDescendants(rootId: string): Set<string> {
  const result = new Set<string>([rootId]);
  let added = true;
  while (added) {
    added = false;
    for (const u of DEMO_ORG_UNITS) {
      if (u.parentId && result.has(u.parentId) && !result.has(u.id)) {
        result.add(u.id);
        added = true;
      }
    }
  }
  return result;
}

function summarizeUnit(unit: OrgUnitNode, gender: OrgAnalyticsFilter["gender"]): OrgUnitSummary {
  const scope = collectDescendants(unit.id);
  let members = 0;
  let bearers = 0;
  let funds = 0;

  for (const m of DEMO_LEAF_METRICS) {
    if (!scope.has(m.unitId)) continue;
    if (gender === "male") {
      members += m.maleMembers;
      bearers += m.maleBearers;
      funds += m.maleFunds;
    } else if (gender === "female") {
      members += m.femaleMembers;
      bearers += m.femaleBearers;
      funds += m.femaleFunds;
    } else {
      members += m.maleMembers + m.femaleMembers;
      bearers += m.maleBearers + m.femaleBearers;
      funds += m.maleFunds + m.femaleFunds;
    }
  }

  return {
    unitId: unit.id,
    unitNameEn: unit.nameEn,
    unitNameHi: unit.nameHi,
    level: unit.level,
    membersCount: members,
    officeBearersCount: bearers,
    fundsCollectedInr: funds,
  };
}

export const phase1DemoRepository: Phase1Repository = {
  getHierarchyLevels() {
    return CONFIGURABLE_HIERARCHY_LEVELS;
  },
  getOrgUnits() {
    return DEMO_ORG_UNITS;
  },
  computeAnalytics(filter: OrgAnalyticsFilter) {
    const activeUnitId =
      filter.gramPanchayatId ||
      filter.blockId ||
      filter.districtId ||
      filter.divisionId ||
      filter.stateId ||
      filter.zoneId ||
      "nat-in";

    const activeUnit =
      DEMO_ORG_UNITS.find((u) => u.id === activeUnitId) || DEMO_ORG_UNITS[0];

    const totals = summarizeUnit(activeUnit, filter.gender);

    const stateUnits = DEMO_ORG_UNITS.filter(
      (u) =>
        u.level === "state" &&
        (!filter.zoneId || u.parentId === filter.zoneId) &&
        (!filter.stateId || u.id === filter.stateId)
    );
    const stateBoxes = stateUnits.map((s) => summarizeUnit(s, filter.gender));

    const nextLevelMap: Record<HierarchyLevelKey, HierarchyLevelKey | null> = {
      national: "zone",
      zone: "state",
      state: "division",
      division: "district",
      district: "block",
      block: "gram_panchayat",
      gram_panchayat: null,
      tehsil: null,
      booth: null,
    };

    const childLevel = nextLevelMap[activeUnit.level];
    const childUnits = childLevel
      ? DEMO_ORG_UNITS.filter((u) => u.parentId === activeUnit.id)
      : [activeUnit];

    const childBreakdown = childUnits.map((c) => summarizeUnit(c, filter.gender));

    return { totals, stateBoxes, childBreakdown };
  },
};

export const INITIAL_AUTO_ACK_MESSAGE =
  "Thank you for sharing your feedback with Rashtriya Parivartan Party (Akhand Bharat). Your feedback has been received and will be reviewed by the concerned team.";

export const INITIAL_DEMO_FEEDBACK: FeedbackItem[] = [
  {
    id: "fb-demo-101",
    category: "suggestion",
    senderName: "Rameshwar Verma (Demo)",
    senderContact: "+91 98XXX XX110",
    subject: "Add District-level announcement filter in Mobile App",
    message:
      "Citizens in Lucknow district would benefit from filtering official notices by district and state.",
    status: "new",
    createdAt: "2026-12-16 09:40 IST",
    replies: [
      {
        id: "rep-auto-101",
        authorName: "Automated Acknowledgement",
        isAutomated: true,
        message: INITIAL_AUTO_ACK_MESSAGE,
        createdAt: "2026-12-16 09:40 IST",
      },
    ],
  },
  {
    id: "fb-demo-102",
    category: "membership",
    senderName: "Sunita Devi (Demo)",
    senderContact: "+91 97XXX XX204",
    subject: "Digital ID card Hindi name spelling check",
    message:
      "Requesting guidance on how members will update Hindi spelling on their membership record once live sync begins.",
    status: "under_review",
    createdAt: "2026-12-15 17:15 IST",
    replies: [
      {
        id: "rep-auto-102",
        authorName: "Automated Acknowledgement",
        isAutomated: true,
        message: INITIAL_AUTO_ACK_MESSAGE,
        createdAt: "2026-12-15 17:15 IST",
      },
    ],
  },
  {
    id: "fb-demo-103",
    category: "general",
    senderName: "Anil Kumar (Demo)",
    senderContact: "+91 96XXX XX319",
    subject: "Constitution PDF readability on mobile",
    message: "The bilingual constitution chapters are clear. Looking forward to downloadable circular PDFs.",
    status: "replied",
    createdAt: "2026-12-14 12:05 IST",
    replies: [
      {
        id: "rep-auto-103",
        authorName: "Automated Acknowledgement",
        isAutomated: true,
        message: INITIAL_AUTO_ACK_MESSAGE,
        createdAt: "2026-12-14 12:05 IST",
      },
      {
        id: "rep-adm-103",
        authorName: "Admin Support (Demo)",
        isAutomated: false,
        message: "Thank you. Official approved PDFs are being organized in Docs & Constitution.",
        createdAt: "2026-12-14 15:20 IST",
      },
    ],
  },
];

export const BANNER_PLACEMENT_OPTIONS: BannerPlacementOption[] = [
  {
    key: "home_top_carousel",
    label: "Home Page — Top Carousel",
    description: "Primary hero slider at the top of the mobile Home dashboard.",
    recommendedSize: "1200 × 640 px",
  },
  {
    key: "home_middle_section",
    label: "Home Page — Middle Section",
    description: "Featured institutional highlight strip mid-way down the Home screen.",
    recommendedSize: "1200 × 520 px",
  },
  {
    key: "membership_page",
    label: "Membership Page",
    description: "Header banner inside the My RPP / Join Party membership workspace.",
    recommendedSize: "1200 × 480 px",
  },
  {
    key: "announcements_page",
    label: "Announcements Page",
    description: "Top notice banner displayed above the official announcements feed.",
    recommendedSize: "1200 × 440 px",
  },
];

export const INITIAL_DEMO_BANNER_PLACEMENTS: DemoBannerPlacementRecord[] = [
  {
    id: "ban-demo-1",
    titleEn: "Rashtriya Parivartan Party — National Portal",
    titleHi: "राष्ट्रीय परिवर्तन पार्टी — आधिकारिक राष्ट्रीय पोर्टल",
    tagEn: "NATIONAL",
    imageUrl: "/assets/images/banner_1_unity.jpg",
    placement: "home_top_carousel",
    sortOrder: 1,
    isActive: true,
    isPublished: true,
    updatedAt: "2026-12-16",
  },
  {
    id: "ban-demo-2",
    titleEn: "Viksit Bharat 2035 & Nation Building 2040",
    titleHi: "विकसित भारत 2035 एवं राष्ट्र निर्माण 2040",
    tagEn: "VISION",
    imageUrl: "/assets/images/banner_2_viksit_bharat.jpg",
    placement: "home_middle_section",
    sortOrder: 1,
    isActive: true,
    isPublished: true,
    updatedAt: "2026-12-16",
  },
  {
    id: "ban-demo-3",
    titleEn: "Join the Organization — Membership Tiers",
    titleHi: "संगठन से जुड़ें — सदस्यता अभियान",
    tagEn: "MEMBERSHIP",
    imageUrl: "/assets/images/banner_3_morchas.jpg",
    placement: "membership_page",
    sortOrder: 1,
    isActive: true,
    isPublished: true,
    updatedAt: "2026-12-16",
  },
  {
    id: "ban-demo-4",
    titleEn: "Transparent Constitutional Governance",
    titleHi: "पारदर्शी संवैधानिक शासन",
    tagEn: "NOTICES",
    imageUrl: "/assets/images/banner_4_governance.jpg",
    placement: "announcements_page",
    sortOrder: 1,
    isActive: false,
    isPublished: false,
    updatedAt: "2026-12-16",
  },
];

export const INITIAL_DEMO_OFFICES: DemoOfficeRecord[] = [
  {
    id: "off-demo-1",
    officeName: "National Headquarters (Demo)",
    officeType: "National HQ",
    level: "national",
    stateName: "Delhi",
    geoAssignment: "New Delhi",
    address: "New Delhi — Official Address Pending Final Confirmation",
    contactInfo: "+91 11-XXXX-XXXX (Demo)",
    status: "active",
    source: "admin",
    updatedAt: "2026-12-16",
  },
  {
    id: "off-demo-2",
    officeName: "Uttar Pradesh State Office (Demo)",
    officeType: "State Office",
    level: "state",
    stateName: "Uttar Pradesh",
    geoAssignment: "Lucknow Division • Lucknow",
    address: "Gomti Nagar, Lucknow (Demo Sample)",
    contactInfo: "+91 522-XXX-XXXX (Demo)",
    status: "active",
    source: "admin",
    updatedAt: "2026-12-16",
  },
];

export const INITIAL_DEMO_SUBMISSIONS: MobileApprovalSubmission[] = [
  {
    id: "sub-demo-1",
    submissionType: "leadership",
    submittedByName: "Vikram Singh (Demo Office-Bearer)",
    submittedByRole: "State Coordinator (Preview)",
    submittedAt: "2026-12-16 10:05 IST",
    status: "pending",
    reviewNote: "",
    leadershipDraft: {
      designationEn: "District Coordinator",
      designationHi: "जिला संयोजक",
      holderNameEn: "Mahendra Pratap (Demo)",
      holderNameHi: "महेंद्र प्रताप (डेमो)",
      portraitUrl: "",
      level: "district",
      geoAssignment: "Uttar Pradesh • Lucknow",
      appointmentStatus: "confirmed",
      sortOrder: 10,
      isPublished: false,
    },
  },
  {
    id: "sub-demo-2",
    submissionType: "office",
    submittedByName: "Meera Rathore (Demo Office-Bearer)",
    submittedByRole: "Division Coordinator (Preview)",
    submittedAt: "2026-12-15 18:20 IST",
    status: "pending",
    reviewNote: "",
    officeDraft: {
      officeName: "Jaipur Division Coordination Office (Demo)",
      officeType: "District Office",
      level: "district",
      stateName: "Rajasthan",
      geoAssignment: "Jaipur Division • Jaipur",
      address: "MI Road, Jaipur (Demo Submission)",
      contactInfo: "+91 141-XXX-XXXX",
      status: "active",
    },
  },
];
