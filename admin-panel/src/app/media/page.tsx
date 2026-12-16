"use client";

import React, { useEffect, useRef, useState } from "react";
import Image from "next/image";
import {
  ArrowDown,
  ArrowUp,
  Edit3,
  Globe,
  LayoutGrid,
  Plus,
  Smartphone,
  Trash2,
  Upload,
  X,
} from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { StatusBadge } from "@/components/common/UiPrimitives";
import { BaseDropdown } from "@/components/dropdowns/BaseDropdown";
import { DeleteConfirmationModal, PublishConfirmationModal } from "@/components/modals/WorkflowModals";
import { AccessibleModalFrame } from "@/components/modals/CentralConfirmationModal";
import { useAdminData } from "@/contexts/AdminDataContext";
import { useConfirmationModal } from "@/contexts/ConfirmationModalContext";
import { usePhase1Demo } from "@/contexts/Phase1DemoContext";
import { BANNER_PLACEMENT_OPTIONS } from "@/data/phase1DemoRepository";
import { createSupabaseBrowserClient } from "@/lib/supabase/client";
import { dbUploadPrivateDraft } from "@/lib/supabase/dataService";
import { HeroBannerItem } from "@/types";
import { BannerPlacementKey, DemoBannerPlacementRecord } from "@/types/phase1Demo";

function MobilePlacementPreview({
  placement,
  title,
  imageUrl,
}: {
  placement: BannerPlacementKey;
  title: string;
  imageUrl: string;
}) {
  const slots: { key: BannerPlacementKey; label: string }[] = [
    { key: "home_top_carousel", label: "Home — Top Carousel" },
    { key: "home_middle_section", label: "Home — Middle Section" },
    { key: "membership_page", label: "Membership Page Header" },
    { key: "announcements_page", label: "Announcements Page Top" },
  ];

  return (
    <div className="rounded-md border border-rpp-border bg-[#F8FAF9] p-3.5 space-y-2.5">
      <div className="flex items-center gap-1.5 text-[11px] font-bold text-rpp-text">
        <Smartphone className="w-3.5 h-3.5 text-rpp-green" />
        Mobile App Placement Preview
      </div>
      <div className="mx-auto w-full max-w-[230px] rounded-xl border-2 border-slate-700 bg-white p-2.5 space-y-2 shadow-subtle">
        <div className="h-2 w-14 mx-auto rounded-full bg-slate-200" />
        {slots.map((s) => {
          const active = s.key === placement;
          return (
            <div
              key={s.key}
              className={`rounded border p-1.5 transition-colors ${
                active
                  ? "border-rpp-green bg-rpp-green-soft/60"
                  : "border-dashed border-slate-200 bg-slate-50/70 opacity-60"
              }`}
            >
              <div className="text-[9px] font-bold text-rpp-text flex items-center justify-between">
                <span>{s.label}</span>
                {active && <span className="text-rpp-green">TARGET</span>}
              </div>
              {active && (
                <div className="mt-1 relative h-12 rounded overflow-hidden border border-emerald-300 bg-slate-100">
                  <Image src={imageUrl} alt={title || "Preview"} fill className="object-cover" />
                  <div className="absolute inset-x-0 bottom-0 bg-black/55 px-1.5 py-0.5 text-[8px] font-semibold text-white truncate">
                    {title || "Banner Preview"}
                  </div>
                </div>
              )}
            </div>
          );
        })}
      </div>
    </div>
  );
}

export default function MediaBannersPage() {
  const { isLiveSupabase, banners, setBanners, refreshData } = useAdminData();
  const { placementBanners, saveBannerPlacement, deleteBannerPlacement, bannerPlacementsError } = usePhase1Demo();
  const { showSuccess, showError } = useConfirmationModal();

  const [activeTab, setActiveTab] = useState<"placements" | "supabase">("placements");

  // Placement modal configuration
  const [placementModalOpen, setPlacementModalOpen] = useState(false);
  const [editingPlacement, setEditingPlacement] = useState<DemoBannerPlacementRecord | null>(null);
  const [pTitleEn, setPTitleEn] = useState("");
  const [pTitleHi, setPTitleHi] = useState("");
  const [pTagEn, setPTagEn] = useState("CAMPAIGN");
  const [pImageUrl, setPImageUrl] = useState("/assets/images/banner_1_unity.jpg");
  const [pPlacement, setPPlacement] = useState<BannerPlacementKey>("home_top_carousel");
  const [pSortOrder, setPSortOrder] = useState("1");
  const [pActive, setPActive] = useState<"active" | "inactive">("active");
  const [pPublished, setPPublished] = useState<"published" | "draft">("published");
  const [placementFilter, setPlacementFilter] = useState<"all" | BannerPlacementKey>("all");

  // Existing Supabase banner creation state
  const [createOpen, setCreateOpen] = useState(false);
  const [titleEn, setTitleEn] = useState("");
  const [titleHi, setTitleHi] = useState("");
  const [tagEn, setTagEn] = useState("CAMPAIGN");
  const [previewUrl, setPreviewUrl] = useState("/assets/images/banner_1_unity.jpg");
  const [selectedFile, setSelectedFile] = useState<File | null>(null);
  const blobUrlsRef = useRef<string[]>([]);

  useEffect(() => {
    const urls = blobUrlsRef.current;
    return () => {
      urls.forEach((u) => URL.revokeObjectURL(u));
    };
  }, []);

  const [publishTarget, setPublishTarget] = useState<HeroBannerItem | null>(null);
  const [deleteTarget, setDeleteTarget] = useState<HeroBannerItem | null>(null);

  const openCreatePlacement = () => {
    setEditingPlacement(null);
    setPTitleEn("");
    setPTitleHi("");
    setPTagEn("CAMPAIGN");
    setPImageUrl("/assets/images/banner_1_unity.jpg");
    setPPlacement("home_top_carousel");
    setPSortOrder(String(placementBanners.length + 1));
    setPActive("active");
    setPPublished("draft");
    setPlacementModalOpen(true);
  };

  const openEditPlacement = (rec: DemoBannerPlacementRecord) => {
    setEditingPlacement(rec);
    setPTitleEn(rec.titleEn);
    setPTitleHi(rec.titleHi);
    setPTagEn(rec.tagEn);
    setPImageUrl(rec.imageUrl);
    setPPlacement(rec.placement);
    setPSortOrder(String(rec.sortOrder));
    setPActive(rec.isActive ? "active" : "inactive");
    setPPublished(rec.isPublished ? "published" : "draft");
    setPlacementModalOpen(true);
  };

  const handleSavePlacement = async (e: React.FormEvent) => {
    e.preventDefault();
    if (pTitleEn.trim().length < 3) {
      showError({ title: "Validation Error", message: "Banner title is required." });
      return;
    }
    const orderNum = Math.max(1, Number(pSortOrder) || 1);
    const today = new Date().toISOString().slice(0, 10);

    if (editingPlacement) {
      const err = await saveBannerPlacement(
        {
          ...editingPlacement,
          titleEn: pTitleEn.trim(),
          titleHi: pTitleHi.trim() || pTitleEn.trim(),
          tagEn: pTagEn.trim() || "INFO",
          imageUrl: pImageUrl,
          placement: pPlacement,
          sortOrder: orderNum,
          isActive: pActive === "active",
          isPublished: pPublished === "published",
          updatedAt: today,
        },
        false
      );
      if (err) {
        showError({ title: "Update Failed", message: err });
        return;
      }
      setPlacementModalOpen(false);
      showSuccess({
        type: "update",
        message: "Banner placement updated.",
      });
      return;
    }

    const newRec: DemoBannerPlacementRecord = {
      id: "",
      titleEn: pTitleEn.trim(),
      titleHi: pTitleHi.trim() || pTitleEn.trim(),
      tagEn: pTagEn.trim() || "INFO",
      imageUrl: pImageUrl,
      placement: pPlacement,
      sortOrder: orderNum,
      isActive: pActive === "active",
      isPublished: pPublished === "published",
      updatedAt: today,
    };
    const err = await saveBannerPlacement(newRec, true);
    if (err) {
      showError({ title: "Create Failed", message: err });
      return;
    }
    setPlacementModalOpen(false);
    showSuccess({
      type: "create",
      message: "Banner placement created.",
    });
  };

  const moveOrder = (index: number, dir: -1 | 1) => {
    const next = [...banners];
    const targetIdx = index + dir;
    if (targetIdx < 0 || targetIdx >= next.length) return;
    [next[index], next[targetIdx]] = [next[targetIdx], next[index]];
    setBanners(next.map((b, i) => ({ ...b, sortOrder: i + 1 })));
  };

  const handleLocalFile = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    if (!["image/jpeg", "image/png", "image/webp"].includes(file.type)) {
      showError({ title: "Invalid Image", message: "Only JPEG, PNG, or WebP images are allowed." });
      return;
    }
    if (previewUrl.startsWith("blob:") && !banners.some((b) => b.imageUrl === previewUrl)) {
      URL.revokeObjectURL(previewUrl);
    }
    const url = URL.createObjectURL(file);
    blobUrlsRef.current.push(url);
    setSelectedFile(file);
    setPreviewUrl(url);
  };

  const closeCreateModal = () => {
    if (previewUrl.startsWith("blob:") && !banners.some((b) => b.imageUrl === previewUrl)) {
      URL.revokeObjectURL(previewUrl);
      setPreviewUrl("/assets/images/banner_1_unity.jpg");
    }
    setSelectedFile(null);
    setCreateOpen(false);
  };

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    if (titleEn.trim().length < 3) {
      showError({ title: "Validation Error", message: "Banner title is required." });
      return;
    }
    if (isLiveSupabase) {
      const supabase = createSupabaseBrowserClient();
      let imagePath = "default_banner.jpg";
      if (selectedFile) {
        const { path, error: upErr } = await dbUploadPrivateDraft(
          supabase,
          "private-media-drafts",
          selectedFile
        );
        if (upErr) {
          showError({ title: "Image Upload Failed", message: upErr });
          return;
        }
        imagePath = path;
      }
      const { error: dbErr } = await supabase.from("hero_banners").insert({
        tag_hi: tagEn,
        tag_en: tagEn,
        title_hi: titleHi || titleEn,
        title_en: titleEn,
        subtitle_hi: "",
        subtitle_en: "",
        image_bucket: "private-media-drafts",
        image_path: imagePath,
        sort_order: banners.length + 1,
        is_active: false,
      });
      if (dbErr) {
        showError({ title: "Database Error", message: dbErr.message });
        return;
      }
      await refreshData();
      closeCreateModal();
      setTitleEn("");
      setTitleHi("");
      showSuccess({ type: "create", message: "Draft banner uploaded to private-media-drafts." });
      return;
    }
    const id = `ban-demo-${Date.now().toString().slice(-4)}`;
    const item: HeroBannerItem = {
      id,
      tagHi: tagEn,
      tagEn,
      titleHi: titleHi || titleEn,
      titleEn,
      subtitleHi: "ड्राफ्ट बैनर पूर्वावलोकन",
      subtitleEn: "Draft banner local preview",
      imageUrl: previewUrl,
      bucket: "private-media-drafts",
      sortOrder: banners.length + 1,
      isActive: false,
      updatedAt: "2026-12-10",
    };
    setBanners((prev) => [...prev, item]);
    setCreateOpen(false);
    setTitleEn("");
    setTitleHi("");
    showSuccess({ type: "create", message: "Draft banner added (local preview only, no remote upload)." });
  };

  const filteredPlacements =
    placementFilter === "all"
      ? placementBanners
      : placementBanners.filter((p) => p.placement === placementFilter);

  return (
    <AdminShell title="Hero Banners & Media" breadcrumb="Public Content / Banners & Media">
      <div className="space-y-4">
        {/* Underline Tabs */}
        <div className="border-b border-rpp-border flex flex-wrap items-center justify-between gap-3">
          <div className="flex items-center gap-6 text-xs font-bold">
            <button
              type="button"
              onClick={() => setActiveTab("placements")}
              className={`pb-2.5 border-b-2 transition-colors ${
                activeTab === "placements"
                  ? "border-rpp-green text-rpp-green"
                  : "border-transparent text-rpp-muted hover:text-rpp-text"
              }`}
            >
              Front-End Banner Placements ({placementBanners.length})
            </button>
            <button
              type="button"
              onClick={() => setActiveTab("supabase")}
              className={`pb-2.5 border-b-2 transition-colors ${
                activeTab === "supabase"
                  ? "border-rpp-green text-rpp-green"
                  : "border-transparent text-rpp-muted hover:text-rpp-text"
              }`}
            >
              Live Supabase Hero Banners ({banners.length})
            </button>
          </div>
          {activeTab === "placements" ? (
            <button
              type="button"
              onClick={openCreatePlacement}
              className="mb-2 inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-xs font-bold text-white"
            >
              <Plus className="w-4 h-4" />
              Add Placement Banner
            </button>
          ) : (
            <button
              type="button"
              onClick={() => setCreateOpen(true)}
              className="mb-2 inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-xs font-bold text-white"
            >
              <Plus className="w-4 h-4" />
              Add Banner
            </button>
          )}
        </div>

        {activeTab === "placements" ? (
          <div className="space-y-4">
            {bannerPlacementsError ? (
              <div className="rounded border border-red-300 bg-red-50 px-3 py-2 text-xs text-red-800">
                <strong>Database error:</strong> {bannerPlacementsError}
              </div>
            ) : null}
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div className="flex flex-wrap items-center gap-2">
                <span className="w-1 h-4 rounded-full bg-[#4F46E5]" />
                <StatusBadge label="Banner Placement & Mobile Slots" tone="blue" />
                <span className="text-xs text-rpp-muted">
                  Configure where each banner appears in the Mobile App.
                </span>
              </div>
              <div className="w-60">
                <BaseDropdown<"all" | BannerPlacementKey>
                  ariaLabel="Filter by front-end placement"
                  value={placementFilter}
                  onChange={setPlacementFilter}
                  options={[
                    { value: "all", label: "All Front-End Placements" },
                    ...BANNER_PLACEMENT_OPTIONS.map((o) => ({ value: o.key, label: o.label })),
                  ]}
                />
              </div>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
              {filteredPlacements.map((b) => {
                const slotMeta = BANNER_PLACEMENT_OPTIONS.find((o) => o.key === b.placement);
                return (
                  <div
                    key={b.id}
                    className="bg-white rounded-md border border-rpp-border overflow-hidden flex flex-col"
                  >
                    <div className="relative h-36 bg-slate-100">
                      <Image src={b.imageUrl} alt={b.titleEn} fill className="object-cover" />
                    </div>
                    <div className="p-4 flex-1 flex flex-col justify-between space-y-3">
                      <div className="space-y-1.5">
                        <div className="flex flex-wrap items-center justify-between gap-1.5">
                          <StatusBadge
                            label={slotMeta?.label || b.placement}
                            tone="blue"
                          />
                          <span className="text-[11px] font-mono font-bold text-rpp-muted">
                            Order #{b.sortOrder}
                          </span>
                        </div>
                        <h3 className="text-xs font-bold text-rpp-text">{b.titleEn}</h3>
                        <p className="text-[11px] text-rpp-muted">{b.titleHi}</p>
                        <div className="flex items-center gap-1.5 pt-1">
                          <StatusBadge
                            label={b.isActive ? "Active" : "Inactive"}
                            tone={b.isActive ? "green" : "red"}
                          />
                          <StatusBadge
                            label={b.isPublished ? "Published" : "Draft"}
                            tone={b.isPublished ? "green" : "amber"}
                          />
                        </div>
                      </div>

                      <div className="pt-2.5 border-t border-rpp-border-light flex items-center justify-between gap-2">
                        <button
                          type="button"
                          onClick={() => openEditPlacement(b)}
                          className="inline-flex items-center gap-1 px-3 py-1.5 rounded border border-rpp-border text-[11px] font-semibold text-rpp-text hover:bg-slate-50"
                        >
                          <Edit3 className="w-3.5 h-3.5" />
                          Edit & Preview
                        </button>
                        <button
                          type="button"
                          onClick={async () => {
                            const err = await deleteBannerPlacement(b.id);
                            if (err) {
                              showError({ title: "Delete Failed", message: err });
                              return;
                            }
                            showSuccess({
                              type: "delete",
                              message: "Placement banner removed.",
                            });
                          }}
                          className="p-1.5 rounded border border-rpp-border-light text-rpp-red hover:bg-rpp-red-soft"
                          title="Remove"
                        >
                          <Trash2 className="w-3.5 h-3.5" />
                        </button>
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>
        ) : (
          <div className="space-y-4">
            <p className="text-xs text-rpp-muted">
              Draft banners stay in <span className="font-mono">private-media-drafts</span>; active
              banners use <span className="font-mono">public-media</span>.
            </p>
            <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
              {banners.map((b, idx) => (
                <div key={b.id} className="bg-white rounded-md border border-rpp-border overflow-hidden flex flex-col">
                  <div className="relative h-40 bg-slate-100">
                    <Image src={b.imageUrl} alt={b.titleEn} fill className="object-cover" />
                  </div>
                  <div className="p-4 flex-1 flex flex-col justify-between space-y-3">
                    <div>
                      <div className="flex items-center justify-between gap-2 mb-1.5">
                        <StatusBadge
                          label={b.isActive ? "ACTIVE (PUBLIC)" : "DRAFT (PRIVATE)"}
                          tone={b.isActive ? "green" : "amber"}
                        />
                        <span className="text-[11px] font-mono font-bold text-rpp-muted">
                          Order #{b.sortOrder}
                        </span>
                      </div>
                      <h3 className="text-xs font-bold text-rpp-text">{b.titleEn}</h3>
                      <p className="text-[11px] text-rpp-muted mt-0.5">{b.titleHi}</p>
                    </div>

                    <div className="pt-2 border-t border-rpp-border-light flex items-center justify-between gap-2">
                      <div className="flex items-center gap-1">
                        <button
                          type="button"
                          disabled={idx === 0}
                          onClick={() => moveOrder(idx, -1)}
                          className="p-1.5 rounded-lg border border-rpp-border-light disabled:opacity-35 hover:bg-slate-50"
                          title="Move Up"
                        >
                          <ArrowUp className="w-3.5 h-3.5" />
                        </button>
                        <button
                          type="button"
                          disabled={idx === banners.length - 1}
                          onClick={() => moveOrder(idx, 1)}
                          className="p-1.5 rounded-lg border border-rpp-border-light disabled:opacity-35 hover:bg-slate-50"
                          title="Move Down"
                        >
                          <ArrowDown className="w-3.5 h-3.5" />
                        </button>
                      </div>
                      <div className="flex items-center gap-1.5">
                        <button
                          type="button"
                          onClick={() => setPublishTarget(b)}
                          className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg border border-rpp-border-light text-[11px] font-semibold text-rpp-green hover:bg-rpp-green-soft"
                        >
                          <Globe className="w-3 h-3" />
                          {b.isActive ? "Unpublish" : "Publish"}
                        </button>
                        <button
                          type="button"
                          onClick={() => setDeleteTarget(b)}
                          className="p-1.5 rounded-lg border border-rpp-border-light text-rpp-red hover:bg-rpp-red-soft"
                          title="Delete Banner"
                        >
                          <Trash2 className="w-3.5 h-3.5" />
                        </button>
                      </div>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}
      </div>

      {/* Placement Create / Edit Modal with Visual Mobile Preview */}
      <AccessibleModalFrame
        open={placementModalOpen}
        onClose={() => setPlacementModalOpen(false)}
        maxWidthClass="max-w-3xl"
      >
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <div className="flex items-center gap-2">
            <LayoutGrid className="w-4 h-4 text-rpp-green" />
            <h3 className="text-sm font-bold text-rpp-text">
              {editingPlacement ? "Edit Banner Placement" : "Create Placement Banner"}
            </h3>
          </div>
          <button
            type="button"
            onClick={() => setPlacementModalOpen(false)}
            aria-label="Close"
            className="p-1.5 rounded-lg hover:bg-slate-100"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        <form onSubmit={handleSavePlacement} className="p-5 grid grid-cols-1 md:grid-cols-12 gap-5 text-xs">
          <div className="md:col-span-7 space-y-3">
            <div>
              <label className="block font-semibold mb-1">Banner Title (EN) *</label>
              <input
                type="text"
                required
                value={pTitleEn}
                onChange={(e) => setPTitleEn(e.target.value)}
                className="w-full rounded-md border border-rpp-border px-3 py-2"
              />
            </div>
            <div>
              <label className="block font-semibold mb-1">शीर्षक (HI)</label>
              <input
                type="text"
                value={pTitleHi}
                onChange={(e) => setPTitleHi(e.target.value)}
                className="w-full rounded-md border border-rpp-border px-3 py-2"
              />
            </div>

            <BaseDropdown<BannerPlacementKey>
              label="Front-End Placement *"
              ariaLabel="Front-End Placement"
              value={pPlacement}
              onChange={setPPlacement}
              options={BANNER_PLACEMENT_OPTIONS.map((o) => ({
                value: o.key,
                label: `${o.label} (${o.recommendedSize})`,
              }))}
            />

            <BaseDropdown<string>
              label="Banner Asset"
              ariaLabel="Banner Asset"
              value={pImageUrl}
              onChange={setPImageUrl}
              options={[
                { value: "/assets/images/banner_1_unity.jpg", label: "Unity Campaign Banner" },
                { value: "/assets/images/banner_2_viksit_bharat.jpg", label: "Viksit Bharat Vision" },
                { value: "/assets/images/banner_3_morchas.jpg", label: "Morchas & Empowerment" },
                { value: "/assets/images/banner_4_governance.jpg", label: "Governance & Integrity" },
              ]}
            />

            <div className="grid grid-cols-3 gap-2.5">
              <div>
                <label className="block font-semibold mb-1">Display Order</label>
                <input
                  type="number"
                  min={1}
                  value={pSortOrder}
                  onChange={(e) => setPSortOrder(e.target.value)}
                  className="w-full rounded-md border border-rpp-border px-3 py-2"
                />
              </div>
              <BaseDropdown<"active" | "inactive">
                label="Active State"
                ariaLabel="Active State"
                value={pActive}
                onChange={setPActive}
                options={[
                  { value: "active", label: "Active" },
                  { value: "inactive", label: "Inactive" },
                ]}
              />
              <BaseDropdown<"published" | "draft">
                label="Publish State"
                ariaLabel="Publish State"
                value={pPublished}
                onChange={setPPublished}
                options={[
                  { value: "published", label: "Published" },
                  { value: "draft", label: "Draft" },
                ]}
              />
            </div>

            <div className="flex justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setPlacementModalOpen(false)}
                className="px-4 py-2 rounded-md border border-rpp-border font-semibold"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="px-4 py-2 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-white font-bold"
              >
                Save Placement
              </button>
            </div>
          </div>

          <div className="md:col-span-5">
            <MobilePlacementPreview
              placement={pPlacement}
              title={pTitleEn}
              imageUrl={pImageUrl}
            />
          </div>
        </form>
      </AccessibleModalFrame>

      {/* Existing Live Supabase Banner Modal */}
      <AccessibleModalFrame open={createOpen} onClose={closeCreateModal} maxWidthClass="max-w-md">
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <h3 className="text-sm font-bold text-rpp-text">Add Banner</h3>
          <button type="button" onClick={closeCreateModal} aria-label="Close" className="p-1.5 rounded-lg hover:bg-slate-100">
            <X className="w-4 h-4" />
          </button>
        </div>
        <form onSubmit={handleCreate} className="p-5 space-y-3.5">
          <div>
            <label className="block text-xs font-semibold mb-1">Banner Title (EN) *</label>
            <input
              type="text"
              value={titleEn}
              onChange={(e) => setTitleEn(e.target.value)}
              className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold mb-1">शीर्षक (HI)</label>
            <input
              type="text"
              value={titleHi}
              onChange={(e) => setTitleHi(e.target.value)}
              className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold mb-1">Tag Label</label>
            <input
              type="text"
              value={tagEn}
              onChange={(e) => setTagEn(e.target.value)}
              className="w-full rounded-lg border border-rpp-border px-3 py-2 text-xs"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold mb-1">Upload Image</label>
            <label className="flex items-center justify-center gap-2 rounded-lg border border-dashed border-rpp-border p-3 text-xs font-semibold text-rpp-muted cursor-pointer hover:bg-slate-50">
              <Upload className="w-4 h-4" />
              <span>Select JPEG / PNG / WebP</span>
              <input type="file" accept="image/jpeg,image/png,image/webp" onChange={handleLocalFile} className="hidden" />
            </label>
          </div>
          <div className="flex justify-end gap-2 pt-2">
            <button type="button" onClick={closeCreateModal} className="px-4 py-2 rounded-lg border border-rpp-border text-xs font-semibold">
              Cancel
            </button>
            <button type="submit" className="px-4 py-2 rounded-lg bg-rpp-green text-white text-xs font-bold">
              Save Draft Banner
            </button>
          </div>
        </form>
      </AccessibleModalFrame>

      <PublishConfirmationModal
        open={Boolean(publishTarget)}
        title={publishTarget?.isActive ? "Move Banner to Private Draft?" : "Publish Banner to Public Media?"}
        consequence={
          publishTarget?.isActive
            ? "Banner will be deactivated and moved to private-media-drafts."
            : "Banner will be marked active and mapped to public-media."
        }
        confirmLabel={publishTarget?.isActive ? "Unpublish" : "Publish"}
        onCancel={() => setPublishTarget(null)}
        onConfirm={() => {
          if (!publishTarget) return;
          const nextActive = !publishTarget.isActive;
          setBanners((prev) =>
            prev.map((b) =>
              b.id === publishTarget.id
                ? {
                    ...b,
                    isActive: nextActive,
                    bucket: nextActive ? "public-media" : "private-media-drafts",
                    updatedAt: "2026-12-10",
                  }
                : b
            )
          );
          setPublishTarget(null);
          showSuccess({ type: "publish", message: "Banner visibility updated in demo store." });
        }}
      />

      <DeleteConfirmationModal
        open={Boolean(deleteTarget)}
        title="Delete Banner"
        entityName={deleteTarget?.titleEn || ""}
        onCancel={() => setDeleteTarget(null)}
        onConfirm={() => {
          if (!deleteTarget) return;
          setBanners((prev) => prev.filter((b) => b.id !== deleteTarget.id));
          setDeleteTarget(null);
          showSuccess({ type: "delete", message: "Banner removed from local demo store." });
        }}
      />
    </AdminShell>
  );
}
