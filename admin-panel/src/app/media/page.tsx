"use client";

import React, { useEffect, useRef, useState } from "react";
import Image from "next/image";
import { ArrowDown, ArrowUp, Globe, Plus, Trash2, Upload, X } from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { StatusBadge } from "@/components/common/UiPrimitives";
import { DeleteConfirmationModal, PublishConfirmationModal } from "@/components/modals/WorkflowModals";
import { AccessibleModalFrame } from "@/components/modals/CentralConfirmationModal";
import { useAdminData } from "@/contexts/AdminDataContext";
import { useConfirmationModal } from "@/contexts/ConfirmationModalContext";
import { createSupabaseBrowserClient } from "@/lib/supabase/client";
import { dbUploadPrivateDraft } from "@/lib/supabase/dataService";
import { HeroBannerItem } from "@/types";

export default function MediaBannersPage() {
  const { isLiveSupabase, banners, setBanners, recordDemoAudit, refreshData } = useAdminData();
  const { showSuccess, showError } = useConfirmationModal();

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

  const moveOrder = (index: number, dir: -1 | 1) => {
    const next = [...banners];
    const targetIdx = index + dir;
    if (targetIdx < 0 || targetIdx >= next.length) return;
    [next[index], next[targetIdx]] = [next[targetIdx], next[index]];
    setBanners(next.map((b, i) => ({ ...b, sortOrder: i + 1 })));
    recordDemoAudit("UPDATE", "hero_banners", next[targetIdx].id, "Reordered Hero banner sequence");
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
    recordDemoAudit("CREATE", "hero_banners", id, `Created draft banner: ${titleEn}`);
    setCreateOpen(false);
    setTitleEn("");
    setTitleHi("");
    showSuccess({ type: "create", message: "Draft banner added (local preview only, no remote upload)." });
  };

  return (
    <AdminShell title="Hero Banners & Media" breadcrumb="Public Content / Banners & Media">
      <div className="space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3 pb-3 border-b border-rpp-border-light">
          <div>
            <h2 className="text-sm font-bold text-rpp-text">Hero Carousel Banners ({banners.length})</h2>
            <p className="text-xs text-rpp-muted">
              Draft banners stay in <span className="font-mono">private-media-drafts</span>; active
              banners use <span className="font-mono">public-media</span>.
            </p>
          </div>
          <button
            type="button"
            onClick={() => setCreateOpen(true)}
            className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-xs font-bold text-white"
          >
            <Plus className="w-4 h-4" />
            Add Banner
          </button>
        </div>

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

      <AccessibleModalFrame open={createOpen} onClose={closeCreateModal} maxWidthClass="max-w-md">
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <h3 className="text-sm font-bold text-rpp-text">Add Banner (Local Preview Only)</h3>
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
            <label className="block text-xs font-semibold mb-1">Local Image Preview (No Remote Upload)</label>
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
          recordDemoAudit(
            nextActive ? "PUBLISH" : "ARCHIVE",
            "hero_banners",
            publishTarget.id,
            `${nextActive ? "Published" : "Unpublished"} banner: ${publishTarget.titleEn}`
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
        onConfirm={(reason) => {
          if (!deleteTarget) return;
          setBanners((prev) => prev.filter((b) => b.id !== deleteTarget.id));
          recordDemoAudit("DELETE", "hero_banners", deleteTarget.id, `Deleted banner (${reason})`);
          setDeleteTarget(null);
          showSuccess({ type: "delete", message: "Banner removed from local demo store." });
        }}
      />
    </AdminShell>
  );
}

