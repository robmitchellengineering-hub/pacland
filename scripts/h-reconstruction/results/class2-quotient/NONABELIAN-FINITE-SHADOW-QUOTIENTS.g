LoadPackage("hap");
F := FreeGroup(25);

relsN1 := [
  F.1*F.23^-1*F.11^-1*F.24^-1,
  F.22^-1*F.16^-1*F.23^-1*F.3,
  F.19*F.22^-1*F.9*F.23,
  F.13^-1*F.23*F.21^-1*F.24^-1,
  F.1*F.19*F.3^-1*F.13,
  F.9*F.11^-1*F.21*F.16,
  F.1*F.2^-1,
  F.2^-1*F.8*F.4^-1*F.3,
  F.19*F.2^-1*F.10^-1,
  F.13^-1*F.4*F.17*F.2^-1,
  F.10^-1*F.17^-1*F.8^-1,
  F.1*F.5*F.15^-1*F.7,
  F.6*F.8*F.5*F.25,
  F.21^-1*F.6*F.19*F.5^-1,
  F.17*F.5^-1*F.9*F.7,
  F.1*F.21^-1*F.25^-1*F.17^-1,
  F.19*F.15^-1*F.9^-1*F.8^-1,
  F.25^-1*F.22^-1*F.12*F.24,
  F.17*F.22^-1*F.10^-1*F.24^-1,
  F.13*F.12^-1*F.10^-1*F.11,
  F.4*F.12^-1,
  F.9*F.4*F.21^-1,
  F.1*F.9*F.10,
  F.21*F.12^-1*F.19,
  F.7*F.16^-1*F.6^-1,
  F.10^-1*F.6*F.13^-1*F.7,
  F.17^-1*F.16^-1*F.13^-1*F.15,
  F.8*F.18*F.11*F.14,
  F.20*F.16*F.18,
  F.17^-1*F.18*F.21*F.20^-1,
  F.10^-1*F.18^-1*F.9*F.14,
  F.8*F.21^-1*F.13,
  F.9*F.3*F.17^-1*F.12^-1,
  F.19*F.25*F.10*F.16^-1,
  F.15*F.20*F.12^-1*F.14^-1,
  F.19*F.20*F.13^-1*F.14
];
G1 := F / relsN1;

rels8 := [
  F.18^-1*F.8*F.14^-1,
  F.12^-1*F.4^-1*F.11^-1,
  F.16^-1*F.7^-1*F.11^-1*F.6,
  F.24^-1*F.1^-1*F.23^-1,
  F.7^-1*F.3*F.5^-1*F.1,
  F.23^-1*F.15*F.22^-1*F.16,
  F.20^-1*F.3^-1*F.14*F.12^-1,
  F.15^-1*F.4*F.8*F.2,
  F.5^-1*F.8*F.6^-1,
  F.24^-1*F.12*F.22,
  F.25^-1*F.20*F.16^-1*F.18,
  F.25^-1*F.2^-1*F.1^-1,
  F.20^-1*F.19^-1*F.14^-1*F.13,
  F.17^-1*F.4^-1*F.13*F.2,
  F.17^-1*F.7^-1*F.9^-1*F.5,
  F.23^-1*F.9^-1*F.22*F.19^-1,
  F.13^-1*F.7*F.10^-1*F.6,
  F.24^-1*F.13^-1*F.23*F.21^-1,
  F.18^-1*F.9*F.14*F.10^-1,
  F.21^-1*F.9*F.4,
  F.24^-1*F.17*F.22^-1*F.10^-1,
  F.21^-1*F.6*F.19*F.5^-1,
  F.19^-1*F.10*F.2,
  F.21^-1*F.18^-1*F.17*F.20,
  F.19^-1*F.8^-1*F.9*F.3,
  F.17^-1*F.12*F.9*F.15,
  F.17^-1*F.16*F.13^-1*F.3,
  F.19^-1*F.1*F.13^-1*F.15,
  F.11^-1*F.10*F.1^-1*F.9,
  F.21^-1*F.9^-1*F.16,
  F.13^-1*F.10*F.12^-1,
  F.21^-1*F.11*F.13*F.8^-1,
  F.21^-1*F.17^-1*F.1^-1,
  F.19^-1*F.16^-1*F.10^-1,
  F.25^-1*F.19^-1*F.12^-1*F.21^-1,
  F.25^-1*F.17^-1*F.8*F.10^-1
];
G8 := F / rels8;

quotients := [
  ["S3", SymmetricGroup(3)],
  ["Q8", QuaternionGroup(8)],
  ["D8", DihedralGroup(8)],
  ["A4", AlternatingGroup(4)],
  ["S4", SymmetricGroup(4)],
  ["SL2F3", SL(2,3)],
  ["A5", AlternatingGroup(5)],
  ["SL2F5", SL(2,5)]
];

Print("Abelian invariants G1 = ", AbelianInvariants(G1), "\n");
Print("Abelian invariants G8 = ", AbelianInvariants(G8), "\n");

for q in quotients do
  local name, Q, q1, q8;
  name := q[1]; Q := q[2];
  q1 := GQuotients(G1, Q);
  q8 := GQuotients(G8, Q);
  Print("QUOTIENT ", name, ": #(G1 onto) = ", Length(q1), ", #(G8 onto) = ", Length(q8), "\n");
  if Length(q1) > 0 then
    # kernel of the first epimorphism for G1: abelian invariants + order
    local h, K;
    h := q1[1];
    K := Kernel(h);
    Print("   G1 kernel order = ", Size(K), ", abelian invariants = ", AbelianInvariants(K), "\n");
  fi;
  if Length(q8) > 0 then
    local h2, K2;
    h2 := q8[1];
    K2 := Kernel(h2);
    Print("   G8 kernel order = ", Size(K2), ", abelian invariants = ", AbelianInvariants(K2), "\n");
  fi;
od;
