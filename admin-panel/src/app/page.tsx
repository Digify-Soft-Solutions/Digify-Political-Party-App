"use client";

import { useEffect } from "react";
import { useRouter } from "next/navigation";
import { useAdminData } from "@/contexts/AdminDataContext";

export default function HomePage() {
  const router = useRouter();
  const { sessionUser } = useAdminData();

  useEffect(() => {
    router.replace(sessionUser ? "/dashboard" : "/login");
  }, [sessionUser, router]);

  return (
    <div className="min-h-[100dvh] flex items-center justify-center bg-rpp-bg text-xs font-semibold text-rpp-muted">
      Loading RPP Admin Console...
    </div>
  );
}

