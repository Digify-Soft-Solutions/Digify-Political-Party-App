"use client";

import React, { useMemo, useState } from "react";
import { AlertTriangle, BookOpen, Edit3, FileText, Globe, Search, Upload, X } from "lucide-react";
import { AdminShell } from "@/components/layout/AdminShell";
import { EmptyState, StatusBadge } from "@/components/common/UiPrimitives";
import { CategorySelectDropdown } from "@/components/dropdowns/CategorySelectDropdown";
import { ReviewBeforeSubmitModal } from "@/components/modals/WorkflowModals";
import { AccessibleModalFrame } from "@/components/modals/CentralConfirmationModal";
import { useAdminData } from "@/contexts/AdminDataContext";
import { useConfirmationModal } from "@/contexts/ConfirmationModalContext";
import { formatDocCategory } from "@/lib/formatters";
import { ConstitutionArticleItem } from "@/types";

export default function DocumentsPage() {
  const {
    isLiveSupabase,
    documents,
    setDocuments,
    articles,
    setArticles,
    recordDemoAudit,
    uploadAndCreateDocumentDb,
    togglePublishDocumentDb,
  } = useAdminData();
  const { showSuccess, showError } = useConfirmationModal();

  const [tab, setTab] = useState<"documents" | "constitution">("documents");
  const [category, setCategory] = useState("all");
  const [query, setQuery] = useState("");
  const [localPdfName, setLocalPdfName] = useState<string | null>(null);

  const [editingArticle, setEditingArticle] = useState<ConstitutionArticleItem | null>(null);
  const [bodyEn, setBodyEn] = useState("");
  const [bodyHi, setBodyHi] = useState("");
  const [reviewOpen, setReviewOpen] = useState(false);

  const filteredDocs = useMemo(() => {
    const q = query.trim().toLowerCase();
    return documents.filter((d) => {
      if (category !== "all" && d.category !== category) return false;
      if (!q) return true;
      return d.titleEn.toLowerCase().includes(q) || d.titleHi.toLowerCase().includes(q);
    });
  }, [documents, category, query]);

  const handleLocalPdf = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const f = e.target.files?.[0];
    if (!f) return;
    if (f.type !== "application/pdf") {
      showError({ title: "Invalid File", message: "Only PDF files are permitted for official documents." });
      return;
    }
    if (isLiveSupabase) {
      const err = await uploadAndCreateDocumentDb(f);
      if (err) {
        showError({ title: "Upload Failed", message: err });
        return;
      }
      setLocalPdfName(f.name);
      showSuccess({ type: "create", message: "PDF uploaded to private-docs-drafts in Supabase Storage." });
      return;
    }
    setLocalPdfName(f.name);
    const id = `doc-demo-${Date.now().toString().slice(-4)}`;
    setDocuments((prev) => [
      {
        id,
        titleHi: f.name,
        titleEn: f.name,
        category: "general",
        docStatus: "registration_draft",
        bucket: "private-docs-drafts",
        fileName: f.name,
        fileSizeLabel: `${Math.max(1, Math.round(f.size / 1024))} KB`,
        version: "Draft Local",
        isPublished: false,
        updatedAt: "2026-12-10",
      },
      ...prev,
    ]);
    recordDemoAudit("CREATE", "official_documents", id, `Added local PDF draft: ${f.name}`);
    showSuccess({ type: "create", message: "PDF selected for local draft preview (no remote upload)." });
  };

  const toggleDocPublish = async (docId: string) => {
    const target = documents.find((d) => d.id === docId);
    if (!target) return;
    if (isLiveSupabase) {
      const err = await togglePublishDocumentDb(target);
      if (err) {
        showError({ title: "Publication Failed", message: err });
        return;
      }
      showSuccess({
        type: "publish",
        message: `${target.titleEn} ${!target.isPublished ? "published to public-docs" : "moved to drafts"}.`,
      });
      return;
    }
    const next = !target.isPublished;
    setDocuments((prev) => prev.map((d) => (d.id === docId ? { ...d, isPublished: next } : d)));
    recordDemoAudit(
      next ? "PUBLISH" : "ARCHIVE",
      "official_documents",
      docId,
      `${next ? "Published" : "Unpublished"} ${target.titleEn}`
    );
    showSuccess({
      type: "publish",
      message: `${target.titleEn} marked as ${next ? "Published" : "Draft"} in demo store.`,
    });
  };

  return (
    <AdminShell title="Documents & Party Constitution" breadcrumb="Public Content / Docs & Constitution">
      <div className="space-y-4">
        <div className="border-b border-rpp-border flex items-center gap-6 overflow-x-auto">
          <button
            type="button"
            onClick={() => setTab("documents")}
            className={`pb-2.5 text-xs font-bold whitespace-nowrap border-b-2 -mb-px transition-colors ${
              tab === "documents"
                ? "border-rpp-green text-rpp-green"
                : "border-transparent text-rpp-muted hover:text-rpp-text"
            }`}
          >
            Official Documents ({documents.length})
          </button>
          <button
            type="button"
            onClick={() => setTab("constitution")}
            className={`pb-2.5 text-xs font-bold whitespace-nowrap border-b-2 -mb-px transition-colors ${
              tab === "constitution"
                ? "border-rpp-green text-rpp-green"
                : "border-transparent text-rpp-muted hover:text-rpp-text"
            }`}
          >
            Constitution Articles ({articles.length})
          </button>
        </div>

        {tab === "documents" ? (
          <div className="space-y-3">
            <div className="flex flex-wrap items-center justify-between gap-2.5">
              <div className="flex flex-wrap items-center gap-2 flex-1 min-w-[240px]">
                <div className="relative flex-1 min-w-[180px] max-w-xs">
                  <Search className="w-4 h-4 text-rpp-muted absolute left-3 top-1/2 -translate-y-1/2" />
                  <input
                    type="text"
                    value={query}
                    onChange={(e) => setQuery(e.target.value)}
                    placeholder="Search documents..."
                    className="w-full h-9 rounded-md border border-rpp-border bg-white pl-9 pr-3 text-xs focus:outline-none focus:border-rpp-green"
                  />
                </div>
                <CategorySelectDropdown value={category} onChange={setCategory} />
              </div>

              <label className="inline-flex items-center gap-1.5 h-9 px-3.5 rounded-md bg-rpp-green hover:bg-rpp-green-dark text-xs font-semibold text-white cursor-pointer">
                <Upload className="w-3.5 h-3.5" />
                Select Local PDF
                <input type="file" accept="application/pdf" onChange={handleLocalPdf} className="hidden" />
              </label>
            </div>

            {localPdfName && (
              <div className="rounded border border-emerald-200 bg-rpp-green-soft px-3.5 py-2 text-xs font-semibold text-rpp-green">
                Local PDF preview queued: <span className="font-mono">{localPdfName}</span> (stored in browser memory only)
              </div>
            )}

            <div className="bg-white rounded border border-rpp-border overflow-hidden">
              {filteredDocs.length === 0 ? (
                <EmptyState
                  title="No matching documents"
                  description="Adjust your search term or category filter."
                  actionLabel="Reset Filters"
                  onAction={() => {
                    setQuery("");
                    setCategory("all");
                  }}
                />
              ) : (
                <>
                  <div className="hidden md:block overflow-x-auto">
                    <table className="w-full text-left border-collapse">
                      <thead>
                        <tr className="border-b border-rpp-border bg-slate-50 text-[11px] font-bold uppercase tracking-wider text-rpp-muted">
                          <th className="py-2.5 px-4">Document Name</th>
                          <th className="py-2.5 px-4">Category</th>
                          <th className="py-2.5 px-4">Version</th>
                          <th className="py-2.5 px-4">File Size</th>
                          <th className="py-2.5 px-4">Status</th>
                          <th className="py-2.5 px-4 text-right">Actions</th>
                        </tr>
                      </thead>
                      <tbody className="divide-y divide-rpp-border-light text-xs">
                        {filteredDocs.map((doc) => (
                          <tr key={doc.id} className="hover:bg-slate-50/70 transition-colors">
                            <td className="py-2.5 px-4">
                              <div className="flex items-center gap-2.5">
                                <FileText className="w-4 h-4 text-rpp-green shrink-0" />
                                <div className="min-w-0">
                                  <div className="font-semibold text-rpp-text truncate">{doc.titleEn}</div>
                                  <div className="text-[11px] text-rpp-muted truncate">{doc.titleHi}</div>
                                </div>
                              </div>
                            </td>
                            <td className="py-2.5 px-4 text-rpp-text font-medium whitespace-nowrap">
                              {formatDocCategory(doc.category)}
                            </td>
                            <td className="py-2.5 px-4 font-mono text-[11px] text-rpp-muted whitespace-nowrap">
                              {doc.version}
                            </td>
                            <td className="py-2.5 px-4 font-mono text-[11px] text-rpp-muted whitespace-nowrap">
                              {doc.fileSizeLabel}
                            </td>
                            <td className="py-2.5 px-4 whitespace-nowrap">
                              <StatusBadge
                                label={doc.isPublished ? "PUBLISHED" : "DRAFT"}
                                tone={doc.isPublished ? "green" : "amber"}
                              />
                            </td>
                            <td className="py-2.5 px-4 text-right whitespace-nowrap">
                              <button
                                type="button"
                                onClick={() => toggleDocPublish(doc.id)}
                                className="inline-flex items-center gap-1 px-2.5 py-1 rounded border border-rpp-border bg-white hover:bg-slate-50 text-[11px] font-semibold text-rpp-text"
                              >
                                <Globe className="w-3 h-3 text-rpp-green" />
                                {doc.isPublished ? "Set Draft" : "Publish"}
                              </button>
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>

                  <div className="md:hidden divide-y divide-rpp-border-light">
                    {filteredDocs.map((doc) => (
                      <div key={doc.id} className="p-3.5 space-y-2">
                        <div className="flex items-start justify-between gap-2">
                          <div className="flex items-start gap-2 min-w-0">
                            <FileText className="w-4 h-4 text-rpp-green shrink-0 mt-0.5" />
                            <div className="min-w-0">
                              <div className="text-xs font-bold text-rpp-text">{doc.titleEn}</div>
                              <div className="text-[11px] text-rpp-muted">{doc.titleHi}</div>
                            </div>
                          </div>
                          <StatusBadge
                            label={doc.isPublished ? "PUBLISHED" : "DRAFT"}
                            tone={doc.isPublished ? "green" : "amber"}
                          />
                        </div>
                        <div className="flex items-center justify-between gap-2 text-[11px] text-rpp-muted">
                          <span>
                            {formatDocCategory(doc.category)} • {doc.version} • {doc.fileSizeLabel}
                          </span>
                          <button
                            type="button"
                            onClick={() => toggleDocPublish(doc.id)}
                            className="px-2.5 py-1 rounded border border-rpp-border bg-white text-[11px] font-semibold text-rpp-text"
                          >
                            {doc.isPublished ? "Set Draft" : "Publish"}
                          </button>
                        </div>
                      </div>
                    ))}
                  </div>
                </>
              )}
            </div>
          </div>
        ) : (
          <div className="space-y-3">
            <div className="rounded border border-amber-200 bg-amber-50/70 px-3.5 py-2.5 flex items-center gap-2.5 text-xs text-amber-900 font-semibold">
              <AlertTriangle className="w-4 h-4 text-amber-700 shrink-0" />
              <span>
                Registration Draft Status: Only articles verified from the owner-supplied source are
                marked complete. Incomplete articles require verbatim Hindi source confirmation.
              </span>
            </div>

            <div className="bg-white rounded border border-rpp-border divide-y divide-rpp-border-light">
              {articles.map((art) => (
                <div key={art.id} className="p-4 space-y-2">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <div className="flex items-center gap-2">
                      <BookOpen className="w-4 h-4 text-rpp-green" />
                      <span className="text-xs font-extrabold text-rpp-text">
                        Article {art.articleNumber}: {art.titleEn}
                      </span>
                    </div>
                    <div className="flex items-center gap-2">
                      <StatusBadge
                        label={art.isCompleteFromSource ? "Source Complete" : "Pending Verbatim Text"}
                        tone={art.isCompleteFromSource ? "green" : "amber"}
                      />
                      <button
                        type="button"
                        onClick={() => {
                          setEditingArticle(art);
                          setBodyEn(art.bodyEn);
                          setBodyHi(art.bodyHi);
                        }}
                        className="inline-flex items-center gap-1 px-2.5 py-1 rounded border border-rpp-border text-[11px] font-semibold hover:bg-slate-50"
                      >
                        <Edit3 className="w-3 h-3" />
                        Edit
                      </button>
                    </div>
                  </div>
                  <p className="text-xs text-rpp-muted whitespace-pre-line">{art.bodyEn}</p>
                  <p className="text-xs text-rpp-text whitespace-pre-line border-t border-rpp-border-light pt-2">
                    {art.bodyHi}
                  </p>
                </div>
              ))}
            </div>
          </div>
        )}
      </div>

      <AccessibleModalFrame open={Boolean(editingArticle)} onClose={() => setEditingArticle(null)} maxWidthClass="max-w-lg">
        <div className="px-5 py-4 border-b border-rpp-border-light flex items-center justify-between">
          <h3 className="text-sm font-bold text-rpp-text">
            Edit Article {editingArticle?.articleNumber}
          </h3>
          <button type="button" onClick={() => setEditingArticle(null)} aria-label="Close" className="p-1.5 rounded-lg hover:bg-slate-100">
            <X className="w-4 h-4" />
          </button>
        </div>
        <div className="p-5 space-y-3">
          <div>
            <label className="block text-xs font-semibold mb-1">English Text</label>
            <textarea
              rows={3}
              value={bodyEn}
              onChange={(e) => setBodyEn(e.target.value)}
              className="w-full rounded border border-rpp-border px-3 py-2 text-xs"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold mb-1">हिन्दी पाठ</label>
            <textarea
              rows={3}
              value={bodyHi}
              onChange={(e) => setBodyHi(e.target.value)}
              className="w-full rounded border border-rpp-border px-3 py-2 text-xs"
            />
          </div>
          <div className="flex justify-end gap-2 pt-2">
            <button type="button" onClick={() => setEditingArticle(null)} className="px-4 py-2 rounded border border-rpp-border text-xs font-semibold">
              Cancel
            </button>
            <button
              type="button"
              onClick={() => setReviewOpen(true)}
              className="px-4 py-2 rounded bg-rpp-green text-white text-xs font-bold"
            >
              Review & Save
            </button>
          </div>
        </div>
      </AccessibleModalFrame>

      <ReviewBeforeSubmitModal
        open={reviewOpen}
        title="Review Constitution Article Update"
        fields={[
          { label: "Article", value: `Article ${editingArticle?.articleNumber ?? ""}` },
          { label: "English Preview", value: bodyEn },
          { label: "Hindi Preview", value: bodyHi },
        ]}
        onReviewEdit={() => setReviewOpen(false)}
        onConfirm={() => {
          if (!editingArticle) return;
          setArticles((prev) =>
            prev.map((a) =>
              a.id === editingArticle.id ? { ...a, bodyEn, bodyHi, updatedAt: "2026-12-10" } : a
            )
          );
          recordDemoAudit(
            "UPDATE",
            "constitution_articles",
            editingArticle.id,
            `Updated Article ${editingArticle.articleNumber} draft`
          );
          setReviewOpen(false);
          setEditingArticle(null);
          showSuccess({ type: "update", message: "Constitution article updated in local demo store." });
        }}
      />
    </AdminShell>
  );
}

