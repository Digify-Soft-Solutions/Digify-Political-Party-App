"use client";

import React, { createContext, useCallback, useContext, useEffect, useState } from "react";
import { isSupabaseConfigured } from "@/lib/supabase/env";
import { createSupabaseBrowserClient } from "@/lib/supabase/client";
import {
  deleteBannerPlacementLive,
  fetchBannerPlacementsLive,
  fetchFeedbackInboxLive,
  fetchLeadershipLive,
  fetchOrgSubmissionsLive,
  fetchPartyOfficesLive,
  replyToFeedbackLive,
  reviewOrgSubmissionLive,
  saveAutoAckMessageLive,
  toggleLeadershipPublishLive,
  updateFeedbackStatusLive,
  upsertBannerPlacementLive,
  upsertLeadershipLive,
  upsertPartyOfficeLive,
} from "@/lib/supabase/dataService";
import { useAdminData } from "@/contexts/AdminDataContext";
import {
  INITIAL_AUTO_ACK_MESSAGE,
  INITIAL_DEMO_BANNER_PLACEMENTS,
  INITIAL_DEMO_FEEDBACK,
  INITIAL_DEMO_OFFICES,
  INITIAL_DEMO_SUBMISSIONS,
} from "@/data/phase1DemoRepository";
import {
  DemoBannerPlacementRecord,
  DemoLeadershipRecord,
  DemoOfficeRecord,
  FeedbackItem,
  FeedbackStatus,
  MobileApprovalSubmission,
} from "@/types/phase1Demo";

interface Phase1DemoContextValue {
  liveLoading: boolean;
  feedbackError: string | null;
  leadershipError: string | null;
  officesError: string | null;
  submissionsError: string | null;
  bannerPlacementsError: string | null;
  refreshLiveModules: () => Promise<void>;

  feedbackItems: FeedbackItem[];
  autoAckMessage: string;
  setAutoAckMessage: (msg: string) => void;
  saveAutoAckMessage: (msg: string) => Promise<string | null>;
  replyToFeedback: (id: string, authorName: string, message: string) => Promise<string | null>;
  updateFeedbackStatus: (id: string, status: FeedbackStatus) => Promise<string | null>;

  placementBanners: DemoBannerPlacementRecord[];
  setPlacementBanners: React.Dispatch<React.SetStateAction<DemoBannerPlacementRecord[]>>;
  saveBannerPlacement: (banner: DemoBannerPlacementRecord, isNew: boolean) => Promise<string | null>;
  deleteBannerPlacement: (id: string) => Promise<string | null>;

  demoLeadership: DemoLeadershipRecord[];
  setDemoLeadership: React.Dispatch<React.SetStateAction<DemoLeadershipRecord[]>>;
  saveLeadership: (record: DemoLeadershipRecord, isNew: boolean) => Promise<string | null>;
  toggleLeadershipPublish: (id: string, nextPublished: boolean) => Promise<string | null>;

  demoOffices: DemoOfficeRecord[];
  setDemoOffices: React.Dispatch<React.SetStateAction<DemoOfficeRecord[]>>;
  saveOffice: (office: DemoOfficeRecord, isNew: boolean) => Promise<string | null>;

  submissions: MobileApprovalSubmission[];
  reviewSubmission: (
    id: string,
    decision: "approved" | "returned" | "rejected",
    reviewNote: string
  ) => Promise<string | null>;
}

const Phase1DemoContext = createContext<Phase1DemoContextValue | null>(null);

export function Phase1DemoProvider({ children }: { children: React.ReactNode }) {
  const isLiveMode = isSupabaseConfigured();
  const { sessionUser, isLiveSupabase } = useAdminData();

  const [liveLoading, setLiveLoading] = useState(false);
  const [feedbackError, setFeedbackError] = useState<string | null>(null);
  const [leadershipError, setLeadershipError] = useState<string | null>(null);
  const [officesError, setOfficesError] = useState<string | null>(null);
  const [submissionsError, setSubmissionsError] = useState<string | null>(null);
  const [bannerPlacementsError, setBannerPlacementsError] = useState<string | null>(null);

  const [feedbackItems, setFeedbackItems] = useState<FeedbackItem[]>(
    isLiveMode ? [] : INITIAL_DEMO_FEEDBACK
  );
  const [autoAckMessage, setAutoAckMessage] = useState<string>(
    isLiveMode ? "" : INITIAL_AUTO_ACK_MESSAGE
  );
  const [placementBanners, setPlacementBanners] = useState<DemoBannerPlacementRecord[]>(
    isLiveMode ? [] : INITIAL_DEMO_BANNER_PLACEMENTS
  );
  const [demoLeadership, setDemoLeadership] = useState<DemoLeadershipRecord[]>(
    isLiveMode ? [] : []
  );
  const [demoOffices, setDemoOffices] = useState<DemoOfficeRecord[]>(
    isLiveMode ? [] : INITIAL_DEMO_OFFICES
  );
  const [submissions, setSubmissions] = useState<MobileApprovalSubmission[]>(
    isLiveMode ? [] : INITIAL_DEMO_SUBMISSIONS
  );

  const refreshLiveModules = useCallback(async () => {
    if (!isLiveSupabase || !sessionUser) return;
    setLiveLoading(true);
    setFeedbackError(null);
    setLeadershipError(null);
    setOfficesError(null);
    setSubmissionsError(null);
    setBannerPlacementsError(null);

    try {
      const supabase = createSupabaseBrowserClient();
      const canFeedback =
        sessionUser.role === "super_admin" || sessionUser.role === "support_admin";
      const canContent =
        sessionUser.role === "super_admin" || sessionUser.role === "content_editor";

      if (canFeedback) {
        const fbRes = await fetchFeedbackInboxLive(supabase);
        if (fbRes.error) setFeedbackError(fbRes.error);
        else {
          setFeedbackItems(fbRes.items);
          setAutoAckMessage(fbRes.autoAck);
        }
      }

      if (canContent) {
        const [ldrRes, offRes, subRes, banRes] = await Promise.all([
          fetchLeadershipLive(supabase),
          fetchPartyOfficesLive(supabase),
          fetchOrgSubmissionsLive(supabase),
          fetchBannerPlacementsLive(supabase),
        ]);
        if (ldrRes.error) setLeadershipError(ldrRes.error);
        else setDemoLeadership(ldrRes.items);

        if (offRes.error) setOfficesError(offRes.error);
        else setDemoOffices(offRes.items);

        if (subRes.error) setSubmissionsError(subRes.error);
        else setSubmissions(subRes.items);

        if (banRes.error) setBannerPlacementsError(banRes.error);
        else setPlacementBanners(banRes.items);
      }
    } catch (err) {
      const msg = err instanceof Error ? err.message : "Failed to load Supabase modules.";
      setFeedbackError(msg);
      setLeadershipError(msg);
    } finally {
      setLiveLoading(false);
    }
  }, [isLiveSupabase, sessionUser]);

  useEffect(() => {
    if (!isLiveSupabase || !sessionUser) return;
    let active = true;
    void Promise.resolve().then(() => {
      if (active) return refreshLiveModules();
    });
    return () => {
      active = false;
    };
  }, [isLiveSupabase, sessionUser, refreshLiveModules]);

  const replyToFeedback = async (
    id: string,
    authorName: string,
    message: string
  ): Promise<string | null> => {
    if (isLiveSupabase) {
      const supabase = createSupabaseBrowserClient();
      const err = await replyToFeedbackLive(
        supabase,
        id,
        sessionUser?.id,
        authorName,
        message
      );
      if (err) return err;
      await refreshLiveModules();
      return null;
    }

    const nowLabel = new Date().toLocaleString("en-IN", {
      year: "numeric",
      month: "2-digit",
      day: "2-digit",
      hour: "2-digit",
      minute: "2-digit",
      hour12: false,
    });
    setFeedbackItems((prev) =>
      prev.map((item) =>
        item.id === id
          ? {
            ...item,
            status: "replied",
            replies: [
              ...item.replies,
              {
                id: `rep-${Date.now()}`,
                authorName,
                isAutomated: false,
                message: message.trim(),
                createdAt: `${nowLabel} IST`,
              },
            ],
          }
          : item
      )
    );
    return null;
  };

  const updateFeedbackStatus = async (
    id: string,
    status: FeedbackStatus
  ): Promise<string | null> => {
    if (isLiveSupabase) {
      const supabase = createSupabaseBrowserClient();
      const err = await updateFeedbackStatusLive(supabase, id, status);
      if (err) return err;
      await refreshLiveModules();
      return null;
    }

    setFeedbackItems((prev) =>
      prev.map((item) => (item.id === id ? { ...item, status } : item))
    );
    return null;
  };

  const saveAutoAckMessage = async (msg: string): Promise<string | null> => {
    if (isLiveSupabase) {
      const supabase = createSupabaseBrowserClient();
      const err = await saveAutoAckMessageLive(supabase, msg);
      if (err) return err;
      setAutoAckMessage(msg.trim());
      return null;
    }
    setAutoAckMessage(msg.trim());
    return null;
  };

  const saveBannerPlacement = async (
    banner: DemoBannerPlacementRecord,
    isNew: boolean
  ): Promise<string | null> => {
    if (isLiveSupabase) {
      const supabase = createSupabaseBrowserClient();
      const res = await upsertBannerPlacementLive(supabase, banner, isNew);
      if (res.error) return res.error;
      await refreshLiveModules();
      return null;
    }
    if (isNew) {
      setPlacementBanners((prev) => [...prev, banner]);
    } else {
      setPlacementBanners((prev) => prev.map((b) => (b.id === banner.id ? banner : b)));
    }
    return null;
  };

  const deleteBannerPlacement = async (id: string): Promise<string | null> => {
    if (isLiveSupabase) {
      const supabase = createSupabaseBrowserClient();
      const err = await deleteBannerPlacementLive(supabase, id);
      if (err) return err;
      await refreshLiveModules();
      return null;
    }
    setPlacementBanners((prev) => prev.filter((b) => b.id !== id));
    return null;
  };

  const saveLeadership = async (
    record: DemoLeadershipRecord,
    isNew: boolean
  ): Promise<string | null> => {
    if (isLiveSupabase) {
      const supabase = createSupabaseBrowserClient();
      const res = await upsertLeadershipLive(supabase, record, isNew);
      if (res.error) return res.error;
      await refreshLiveModules();
      return null;
    }
    if (isNew) {
      setDemoLeadership((prev) => [...prev, record]);
    } else {
      setDemoLeadership((prev) => prev.map((r) => (r.id === record.id ? record : r)));
    }
    return null;
  };

  const toggleLeadershipPublish = async (
    id: string,
    nextPublished: boolean
  ): Promise<string | null> => {
    if (isLiveSupabase) {
      const supabase = createSupabaseBrowserClient();
      const err = await toggleLeadershipPublishLive(supabase, id, nextPublished);
      if (err) return err;
      await refreshLiveModules();
      return null;
    }
    setDemoLeadership((prev) =>
      prev.map((r) => (r.id === id ? { ...r, isPublished: nextPublished } : r))
    );
    return null;
  };

  const saveOffice = async (
    office: DemoOfficeRecord,
    isNew: boolean
  ): Promise<string | null> => {
    if (isLiveSupabase) {
      const supabase = createSupabaseBrowserClient();
      const res = await upsertPartyOfficeLive(supabase, office, isNew, sessionUser?.id);
      if (res.error) return res.error;
      await refreshLiveModules();
      return null;
    }
    if (isNew) {
      setDemoOffices((prev) => [office, ...prev]);
    } else {
      setDemoOffices((prev) => prev.map((o) => (o.id === office.id ? office : o)));
    }
    return null;
  };

  const reviewSubmission = async (
    id: string,
    decision: "approved" | "returned" | "rejected",
    reviewNote: string
  ): Promise<string | null> => {
    const target = submissions.find((s) => s.id === id);
    if (!target) return "Submission not found.";

    if (isLiveSupabase) {
      const supabase = createSupabaseBrowserClient();
      const err = await reviewOrgSubmissionLive(
        supabase,
        target,
        decision,
        reviewNote,
        sessionUser?.id
      );
      if (err) return err;
      await refreshLiveModules();
      return null;
    }

    setSubmissions((prev) =>
      prev.map((s) =>
        s.id === id ? { ...s, status: decision, reviewNote: reviewNote.trim() } : s
      )
    );
    return null;
  };

  return (
    <Phase1DemoContext.Provider
      value={{
        liveLoading,
        feedbackError,
        leadershipError,
        officesError,
        submissionsError,
        bannerPlacementsError,
        refreshLiveModules,
        feedbackItems,
        autoAckMessage,
        setAutoAckMessage,
        saveAutoAckMessage,
        replyToFeedback,
        updateFeedbackStatus,
        placementBanners,
        setPlacementBanners,
        saveBannerPlacement,
        deleteBannerPlacement,
        demoLeadership,
        setDemoLeadership,
        saveLeadership,
        toggleLeadershipPublish,
        demoOffices,
        setDemoOffices,
        saveOffice,
        submissions,
        reviewSubmission,
      }}
    >
      {children}
    </Phase1DemoContext.Provider>
  );
}

export function usePhase1Demo() {
  const ctx = useContext(Phase1DemoContext);
  if (!ctx) {
    throw new Error("usePhase1Demo must be used inside Phase1DemoProvider");
  }
  return ctx;
}
