import { createFileRoute } from "@tanstack/react-router";
import { PublicLayout } from "@/components/app/PublicLayout";
import { Card, CardContent } from "@/components/ui/card";

const TITLE = "How the NSSN prototype works — architecture and lifecycle";
const DESCRIPTION =
  "Architecture, record lifecycle, number format and security controls of the National Social Security Numbering System academic prototype.";

export const Route = createFileRoute("/about")({
  head: () => ({
    meta: [
      { title: TITLE },
      { name: "description", content: DESCRIPTION },
      { property: "og:title", content: TITLE },
      { property: "og:description", content: DESCRIPTION },
      { property: "og:type", content: "article" },
      { name: "twitter:card", content: "summary_large_image" },
    ],
  }),
  component: About,
});

const LIFECYCLE = [
  ["Pre-search", "An officer searches existing records before creating anything new."],
  ["Capture", "Personal, contact, family, document and simulated biometric details are recorded."],
  ["Submit", "The application enters the review queue with a duplicate risk band attached."],
  ["Review", "A different officer approves, rejects or returns the application with a reason."],
  ["Issue", "On approval a unique NSSN is generated, stored immutably and linked to the person."],
  ["Serve", "The holder sees a masked number, a digital card and their verification history."],
];

function About() {
  return (
    <PublicLayout>
      <article className="mx-auto max-w-3xl px-4 py-16">
        <h1 className="text-3xl font-bold tracking-tight text-foreground">How the prototype works</h1>
        <p className="mt-4 text-muted-foreground">
          The system is a single-source identity register. Each person has exactly one record and at
          most one active social security number. All data in this deployment is fictional and the
          system makes no claim of official status.
        </p>

        <h2 className="mt-10 text-xl font-semibold text-foreground">Record lifecycle</h2>
        <ol className="mt-4 space-y-3">
          {LIFECYCLE.map(([step, body], i) => (
            <li key={step} className="flex gap-4">
              <span className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-primary text-xs font-semibold text-primary-foreground">
                {i + 1}
              </span>
              <div>
                <p className="text-sm font-semibold text-foreground">{step}</p>
                <p className="text-sm text-muted-foreground">{body}</p>
              </div>
            </li>
          ))}
        </ol>

        <h2 className="mt-10 text-xl font-semibold text-foreground">Number format</h2>
        <Card className="mt-4">
          <CardContent className="pt-6 text-sm text-muted-foreground">
            <p className="font-mono text-base text-foreground">NSSN-YYYY-RR-XXXXXXXX-C</p>
            <ul className="mt-3 list-disc space-y-1 pl-5">
              <li><strong>YYYY</strong> — year of issuance.</li>
              <li><strong>RR</strong> — region code of the issuing registration centre.</li>
              <li><strong>XXXXXXXX</strong> — eight digits from a cryptographically secure generator.</li>
              <li><strong>C</strong> — check digit that detects typing and transposition errors.</li>
            </ul>
            <p className="mt-3">
              Numbers are never used as database keys, are unique in the database, are immutable once
              issued, and are masked in every interface by default.
            </p>
          </CardContent>
        </Card>

        <h2 className="mt-10 text-xl font-semibold text-foreground">Security controls</h2>
        <ul className="mt-4 list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>Row-level security on every table, with role checks in a dedicated security function.</li>
          <li>Server-side validation of all input; no trust in client-supplied roles.</li>
          <li>Identification numbers stored encrypted with a separate blind index for duplicate lookup.</li>
          <li>Append-only audit log where each event hashes the previous one, making tampering detectable.</li>
          <li>Failed-login tracking, account lockout and separation of duties on approvals.</li>
        </ul>
        <p className="mt-6 text-sm text-muted-foreground">
          These controls significantly reduce fraud and make tampering detectable. No system is
          unhackable, and this prototype is not certified for production use.
        </p>
      </article>
    </PublicLayout>
  );
}
