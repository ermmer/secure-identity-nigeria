import { createFileRoute } from "@tanstack/react-router";
import { useQuery } from "@tanstack/react-query";
import {
  Users,
  FileClock,
  BadgeCheck,
  AlertTriangle,
  Copy,
  IdCard,
  Loader2,
} from "lucide-react";
import { supabase } from "@/integrations/supabase/client";
import { useAuth } from "@/hooks/useAuth";
import { primaryRole, ROLE_LABELS, ROLE_SUMMARY } from "@/lib/roles";
import { AppShell } from "@/components/app/AppShell";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Skeleton } from "@/components/ui/skeleton";

const TITLE = "Dashboard — NSSN prototype";
const DESCRIPTION = "Role-based overview of registrations, reviews, issued numbers and alerts.";

export const Route = createFileRoute("/_authenticated/dashboard")({
  ssr: false,
  head: () => ({
    meta: [
      { title: TITLE },
      { name: "description", content: DESCRIPTION },
      { property: "og:title", content: TITLE },
      { property: "og:description", content: DESCRIPTION },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { name: "robots", content: "noindex" },
    ],
  }),
  component: Dashboard,
});

function maskNssn(nssn: string) {
  const parts = nssn.split("-");
  if (parts.length !== 5) return "••••";
  const body = parts[3] ?? "";
  return `${parts[0]}-${parts[1]}-${parts[2]}-••••${body.slice(-2)}-${parts[4]}`;
}

function useStaffStats() {
  return useQuery({
    queryKey: ["dashboard", "staff-stats"],
    queryFn: async () => {
      const count = async (
        table: "persons" | "registration_applications" | "social_security_numbers" | "security_alerts" | "duplicate_matches",
        build?: (q: any) => any,
      ) => {
        let q = supabase.from(table).select("id", { count: "exact", head: true });
        if (build) q = build(q);
        const { count: c } = await q;
        return c ?? 0;
      };

      const [persons, pending, issued, alerts, duplicates] = await Promise.all([
        count("persons"),
        count("registration_applications", (q) => q.in("status", ["submitted", "under_review"])),
        count("social_security_numbers", (q) => q.eq("is_active", true)),
        count("security_alerts", (q) => q.eq("status", "open")),
        count("duplicate_matches", (q) => q.eq("resolved", false)),
      ]);

      const { data: recent } = await supabase
        .from("registration_applications")
        .select("id, reference_number, status, applicant_type, created_at")
        .order("created_at", { ascending: false })
        .limit(6);

      return { persons, pending, issued, alerts, duplicates, recent: recent ?? [] };
    },
  });
}

function useCitizenRecord(userId: string | undefined) {
  return useQuery({
    queryKey: ["dashboard", "citizen", userId],
    enabled: !!userId,
    queryFn: async () => {
      const { data: person } = await supabase
        .from("persons")
        .select("id, first_name, surname, status, applicant_type")
        .eq("user_id", userId!)
        .maybeSingle();

      if (!person) return { person: null, application: null, nssn: null };

      const [{ data: application }, { data: nssn }] = await Promise.all([
        supabase
          .from("registration_applications")
          .select("reference_number, status, created_at")
          .eq("person_id", person.id)
          .order("created_at", { ascending: false })
          .limit(1)
          .maybeSingle(),
        supabase
          .from("social_security_numbers")
          .select("nssn, issued_at, is_active")
          .eq("person_id", person.id)
          .eq("is_active", true)
          .maybeSingle(),
      ]);

      return { person, application, nssn };
    },
  });
}

function StatCard({
  icon: Icon,
  label,
  value,
  loading,
}: {
  icon: typeof Users;
  label: string;
  value: number | undefined;
  loading: boolean;
}) {
  return (
    <Card>
      <CardContent className="flex items-center gap-4 pt-6">
        <span className="flex h-10 w-10 items-center justify-center rounded-md bg-accent text-accent-foreground">
          <Icon className="h-5 w-5" />
        </span>
        <div>
          <p className="text-xs uppercase tracking-wide text-muted-foreground">{label}</p>
          {loading ? (
            <Skeleton className="mt-1 h-6 w-12" />
          ) : (
            <p className="text-2xl font-semibold text-foreground">{value ?? 0}</p>
          )}
        </div>
      </CardContent>
    </Card>
  );
}

const STATUS_TONE: Record<string, string> = {
  draft: "secondary",
  submitted: "default",
  under_review: "default",
  returned_for_correction: "destructive",
  approved: "default",
  rejected: "destructive",
  number_issued: "default",
};

function Dashboard() {
  const { roles, fullName, user } = useAuth();
  const role = primaryRole(roles);
  const isCitizenOnly = role === "citizen";

  const staff = useStaffStats();
  const citizen = useCitizenRecord(user?.id);

  return (
    <AppShell title="Dashboard" description={ROLE_SUMMARY[role]}>
      <div className="space-y-8">
        <div>
          <h2 className="text-xl font-semibold text-foreground">
            Welcome{fullName ? `, ${fullName}` : ""}
          </h2>
          <p className="mt-1 text-sm text-muted-foreground">
            Signed in as {ROLE_LABELS[role]}. All figures below come from fictional prototype data.
          </p>
        </div>

        {isCitizenOnly ? (
          <div className="grid gap-4 lg:grid-cols-2">
            <Card>
              <CardHeader>
                <CardTitle className="flex items-center gap-2 text-base">
                  <IdCard className="h-4 w-4 text-primary" /> My social security number
                </CardTitle>
                <CardDescription>Masked by default. Reveal is logged.</CardDescription>
              </CardHeader>
              <CardContent>
                {citizen.isLoading ? (
                  <Loader2 className="h-5 w-5 animate-spin text-primary" />
                ) : citizen.data?.nssn ? (
                  <p className="font-mono text-lg font-semibold text-foreground">
                    {maskNssn(citizen.data.nssn.nssn)}
                  </p>
                ) : (
                  <p className="text-sm text-muted-foreground">
                    No number issued yet. A number is generated once your application is approved.
                  </p>
                )}
              </CardContent>
            </Card>

            <Card>
              <CardHeader>
                <CardTitle className="text-base">My application</CardTitle>
                <CardDescription>Latest registration status.</CardDescription>
              </CardHeader>
              <CardContent className="space-y-2 text-sm">
                {citizen.isLoading ? (
                  <Loader2 className="h-5 w-5 animate-spin text-primary" />
                ) : citizen.data?.application ? (
                  <>
                    <p className="font-mono text-foreground">
                      {citizen.data.application.reference_number}
                    </p>
                    <Badge variant="secondary">
                      {citizen.data.application.status.replaceAll("_", " ")}
                    </Badge>
                  </>
                ) : (
                  <p className="text-muted-foreground">
                    No record is linked to this account yet. Visit a registration centre in the
                    prototype workflow to be enrolled.
                  </p>
                )}
              </CardContent>
            </Card>
          </div>
        ) : (
          <>
            <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-5">
              <StatCard icon={Users} label="Person records" value={staff.data?.persons} loading={staff.isLoading} />
              <StatCard icon={FileClock} label="Awaiting review" value={staff.data?.pending} loading={staff.isLoading} />
              <StatCard icon={BadgeCheck} label="Active numbers" value={staff.data?.issued} loading={staff.isLoading} />
              <StatCard icon={Copy} label="Open duplicate flags" value={staff.data?.duplicates} loading={staff.isLoading} />
              <StatCard icon={AlertTriangle} label="Open alerts" value={staff.data?.alerts} loading={staff.isLoading} />
            </div>

            <Card>
              <CardHeader>
                <CardTitle className="text-base">Recent applications</CardTitle>
                <CardDescription>Most recently created registration applications.</CardDescription>
              </CardHeader>
              <CardContent>
                {staff.isLoading ? (
                  <Loader2 className="h-5 w-5 animate-spin text-primary" />
                ) : staff.data?.recent.length ? (
                  <ul className="divide-y divide-border">
                    {staff.data.recent.map((app) => (
                      <li key={app.id} className="flex flex-wrap items-center gap-3 py-3 text-sm">
                        <span className="font-mono text-foreground">{app.reference_number}</span>
                        <Badge variant="outline">{app.applicant_type.replaceAll("_", " ")}</Badge>
                        <Badge
                          variant={
                            (STATUS_TONE[app.status] as "default" | "secondary" | "destructive") ??
                            "secondary"
                          }
                          className="capitalize"
                        >
                          {app.status.replaceAll("_", " ")}
                        </Badge>
                        <span className="ml-auto text-xs text-muted-foreground">
                          {new Date(app.created_at).toLocaleDateString()}
                        </span>
                      </li>
                    ))}
                  </ul>
                ) : (
                  <p className="text-sm text-muted-foreground">
                    No applications are visible to your role yet.
                  </p>
                )}
              </CardContent>
            </Card>
          </>
        )}
      </div>
    </AppShell>
  );
}
