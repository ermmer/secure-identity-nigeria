import {
  LayoutDashboard,
  UserPlus,
  ShieldCheck,
  Search,
  Users,
  Building2,
  ScrollText,
  AlertTriangle,
  IdCard,
  FileWarning,
  BarChart3,
  type LucideIcon,
} from "lucide-react";

export type AppRole =
  | "super_admin"
  | "registration_officer"
  | "verification_officer"
  | "security_auditor"
  | "citizen";

export const ROLE_LABELS: Record<AppRole, string> = {
  super_admin: "Super Administrator",
  registration_officer: "Registration Officer",
  verification_officer: "Verification Officer",
  security_auditor: "Security Auditor",
  citizen: "Citizen / Legal Migrant",
};

export const ROLE_SUMMARY: Record<AppRole, string> = {
  super_admin: "Manage staff accounts, roles, centres, settings and system reports.",
  registration_officer: "Register citizens and legal migrants, upload evidence, submit applications.",
  verification_officer: "Review applications, resolve duplicate flags, approve and issue numbers.",
  security_auditor: "Read-only access to audit logs, login attempts and security alerts.",
  citizen: "View your masked record, application status, digital card and requests.",
};

export interface NavItem {
  to: string;
  label: string;
  icon: LucideIcon;
  roles: AppRole[];
  /** false while the screen is still scheduled for a later phase */
  ready?: boolean;
}

export const NAV_ITEMS: NavItem[] = [
  {
    to: "/dashboard",
    label: "Dashboard",
    icon: LayoutDashboard,
    roles: ["super_admin", "registration_officer", "verification_officer", "security_auditor", "citizen"],
    ready: true,
  },
  { to: "/registrations", label: "Registrations", icon: UserPlus, roles: ["super_admin", "registration_officer"] },
  { to: "/review", label: "Review queue", icon: ShieldCheck, roles: ["super_admin", "verification_officer"] },
  { to: "/duplicates", label: "Duplicate flags", icon: FileWarning, roles: ["super_admin", "verification_officer"] },
  { to: "/verify", label: "Identity verification", icon: Search, roles: ["super_admin", "verification_officer", "registration_officer"] },
  { to: "/card", label: "My digital card", icon: IdCard, roles: ["citizen"] },
  { to: "/staff", label: "Staff & roles", icon: Users, roles: ["super_admin"] },
  { to: "/centres", label: "Registration centres", icon: Building2, roles: ["super_admin"] },
  { to: "/audit", label: "Audit log", icon: ScrollText, roles: ["super_admin", "security_auditor"] },
  { to: "/alerts", label: "Security alerts", icon: AlertTriangle, roles: ["super_admin", "security_auditor"] },
  { to: "/reports", label: "Reports", icon: BarChart3, roles: ["super_admin", "security_auditor"] },
];

export function navForRoles(roles: AppRole[]): NavItem[] {
  return NAV_ITEMS.filter((item) => item.roles.some((r) => roles.includes(r)));
}

export function primaryRole(roles: AppRole[]): AppRole {
  const order: AppRole[] = [
    "super_admin",
    "verification_officer",
    "registration_officer",
    "security_auditor",
    "citizen",
  ];
  return order.find((r) => roles.includes(r)) ?? "citizen";
}
