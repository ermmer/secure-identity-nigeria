import { createFileRoute } from "@tanstack/react-router";
import { PublicLayout } from "@/components/app/PublicLayout";

const TITLE = "Privacy & data protection — NSSN prototype";
const DESCRIPTION =
  "How the NSSN academic prototype handles personal data: lawful basis, data minimisation, retention, holder rights and security measures.";

export const Route = createFileRoute("/privacy")({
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
  component: Privacy,
});

const SECTIONS = [
  {
    heading: "Nature of this deployment",
    body: "This is an academic prototype. Every record, document and number in it is fictional. Do not enter real personal data.",
  },
  {
    heading: "Data minimisation",
    body: "Each role can only reach the fields its duties require. Identification numbers are masked by default and revealed only for a stated purpose, which is logged.",
  },
  {
    heading: "Purpose limitation",
    body: "Verification requests must carry a purpose and an organisation. Every lookup is written to the verification history that the holder can see.",
  },
  {
    heading: "Holder rights",
    body: "Holders can view their own record, request corrections with supporting evidence, see who verified their number, and report a lost or compromised number.",
  },
  {
    heading: "Security measures",
    body: "Encrypted transport, encrypted identification numbers, private document storage with short-lived links, row-level security, audit hash chaining, rate limiting and account lockout.",
  },
  {
    heading: "Retention",
    body: "Records are versioned and soft-deleted rather than erased, so that the audit trail stays complete. Audit entries are append-only and cannot be edited or deleted by any role.",
  },
];

function Privacy() {
  return (
    <PublicLayout>
      <article className="mx-auto max-w-3xl px-4 py-16">
        <h1 className="text-3xl font-bold tracking-tight text-foreground">
          Privacy &amp; data protection
        </h1>
        <p className="mt-4 text-muted-foreground">
          The prototype is designed around data minimisation, purpose limitation and accountability.
        </p>
        <div className="mt-10 space-y-8">
          {SECTIONS.map((s) => (
            <section key={s.heading}>
              <h2 className="text-lg font-semibold text-foreground">{s.heading}</h2>
              <p className="mt-2 text-sm text-muted-foreground">{s.body}</p>
            </section>
          ))}
        </div>
      </article>
    </PublicLayout>
  );
}
