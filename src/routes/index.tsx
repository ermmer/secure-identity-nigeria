import { createFileRoute, Link } from "@tanstack/react-router";
import {
  UserPlus,
  ShieldCheck,
  Fingerprint,
  IdCard,
  ScrollText,
  Copy,
  ArrowRight,
} from "lucide-react";
import { PublicLayout } from "@/components/app/PublicLayout";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { ROLE_LABELS, ROLE_SUMMARY, type AppRole } from "@/lib/roles";

const TITLE = "NSSN Prototype — National Social Security Numbering System";
const DESCRIPTION =
  "Academic prototype of a national social security numbering system: registration, duplicate detection, verification workflows, NSSN issuance and digital cards. Fictional data only.";

export const Route = createFileRoute("/")({
  head: () => ({
    meta: [
      { title: TITLE },
      { name: "description", content: DESCRIPTION },
      { property: "og:title", content: TITLE },
      { property: "og:description", content: DESCRIPTION },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
    ],
  }),
  component: Index,
});

const MODULES = [
  {
    icon: UserPlus,
    title: "Registration",
    body: "Guided capture of citizen and legal-migrant records with document evidence and simulated biometric references.",
  },
  {
    icon: Copy,
    title: "Duplicate detection",
    body: "Weighted matching across identity numbers, names, dates of birth and document hashes produces a risk band before approval.",
  },
  {
    icon: ShieldCheck,
    title: "Verification workflow",
    body: "Separation of duties: the officer who submits an application can never approve it. Every decision is recorded with a reason.",
  },
  {
    icon: Fingerprint,
    title: "NSSN issuance",
    body: "Format NSSN-YYYY-RR-XXXXXXXX-C with a cryptographically random body and a check digit, issued only after approval.",
  },
  {
    icon: IdCard,
    title: "Digital card",
    body: "Holders view a masked number, a shareable verification token and their own verification history.",
  },
  {
    icon: ScrollText,
    title: "Tamper-evident audit",
    body: "Append-only audit log with a hash chain, login-attempt tracking and security alerts for auditors.",
  },
];

const ROLES: AppRole[] = [
  "super_admin",
  "registration_officer",
  "verification_officer",
  "security_auditor",
  "citizen",
];

function Index() {
  return (
    <PublicLayout>
      <section className="border-b border-border bg-gradient-to-b from-accent/50 to-background">
        <div className="mx-auto max-w-6xl px-4 py-16 lg:py-24">
          <Badge variant="secondary" className="mb-4">Academic prototype</Badge>
          <h1 className="max-w-3xl text-3xl font-bold tracking-tight text-foreground sm:text-5xl">
            A secure national social security numbering system
          </h1>
          <p className="mt-4 max-w-2xl text-base text-muted-foreground sm:text-lg">
            One record per person, one number for life. This prototype demonstrates registration,
            duplicate detection, verification, number issuance and tamper-evident auditing for
            citizens and legally documented migrants — using entirely fictional data.
          </p>
          <div className="mt-8 flex flex-wrap gap-3">
            <Button size="lg" asChild>
              <Link to="/auth">
                Sign in to the prototype <ArrowRight className="ml-1 h-4 w-4" />
              </Link>
            </Button>
            <Button size="lg" variant="outline" asChild>
              <Link to="/about">How it works</Link>
            </Button>
          </div>
          <dl className="mt-12 grid gap-6 sm:grid-cols-3">
            {[
              ["NSSN-YYYY-RR-XXXXXXXX-C", "Number format with check digit"],
              ["5 roles", "Least-privilege access control"],
              ["Hash-chained", "Append-only audit trail"],
            ].map(([value, label]) => (
              <div key={label} className="rounded-lg border border-border bg-card p-4">
                <dt className="text-xs uppercase tracking-wide text-muted-foreground">{label}</dt>
                <dd className="mt-1 text-sm font-semibold text-foreground">{value}</dd>
              </div>
            ))}
          </dl>
        </div>
      </section>

      <section className="mx-auto max-w-6xl px-4 py-16">
        <h2 className="text-2xl font-semibold text-foreground">Core modules</h2>
        <p className="mt-2 max-w-2xl text-sm text-muted-foreground">
          Each module is enforced server-side with validation, row-level security and audit logging.
        </p>
        <div className="mt-8 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {MODULES.map((m) => (
            <Card key={m.title}>
              <CardHeader>
                <m.icon className="h-5 w-5 text-primary" />
                <CardTitle className="text-base">{m.title}</CardTitle>
                <CardDescription>{m.body}</CardDescription>
              </CardHeader>
            </Card>
          ))}
        </div>
      </section>

      <section className="border-t border-border bg-secondary/40">
        <div className="mx-auto max-w-6xl px-4 py-16">
          <h2 className="text-2xl font-semibold text-foreground">Roles and permissions</h2>
          <div className="mt-8 grid gap-4 md:grid-cols-2">
            {ROLES.map((role) => (
              <Card key={role}>
                <CardContent className="pt-6">
                  <h3 className="text-sm font-semibold text-foreground">{ROLE_LABELS[role]}</h3>
                  <p className="mt-1 text-sm text-muted-foreground">{ROLE_SUMMARY[role]}</p>
                </CardContent>
              </Card>
            ))}
          </div>
        </div>
      </section>
    </PublicLayout>
  );
}
