# Independent verifier (GAP) for the hypotheses of Javaheri's Corollary 3.6 (arXiv:2511.19285 v2).
# Reads lines  SEQ n i L b_1 ... b_L  (0-based indices into AsSSortedList(SmallGroup(n,i)), L = n-1)
# and checks with GAP's own arithmetic that
#   (1) G is binary (exactly one involution z) with a cyclic Sylow 2-subgroup of order >= 4;
#   (2) 1, b_1, ..., b_{n-1} is a sequencing: the b_j together with 1 are all of G, and the quotients
#       c_j = b_{j-1}^-1 b_j (b_0 = 1), j = 1..n-1, are the n-1 non-identity elements, each once;
#   (3) b_{n-1} = z;
#   (4) G has exactly one subgroup of index 2, K (so exactly one surjection chi: G -> Z2),
#       z is in K (chi(z) = 0) and b_1 is not in K (chi(b_1) = 1).
# Written separately from terrace_sa.c (which computes chi from squares in a Cayley table). AI-generated (Claude).
VerifySeqLine := function(n, i, seq)
  local G, L, b, c, z, S, K, j;
  G := SmallGroup(n, i); L := AsSSortedList(G);
  if Length(seq) <> n-1 then return "length"; fi;
  z := Filtered(L, x -> Order(x) = 2);
  if Length(z) <> 1 then return "not binary"; fi;
  z := z[1];
  S := SylowSubgroup(G, 2);
  if not (IsCyclic(S) and Size(S) >= 4) then return "Sylow 2-subgroup not cyclic of order >= 4"; fi;
  b := Concatenation([One(G)], List(seq, k -> L[k+1]));
  if Set(b) <> L then return "partial products not a permutation of G"; fi;
  c := List([2..n], j -> b[j-1]^-1 * b[j]);
  if Set(c) <> Difference(L, [One(G)]) or Length(c) <> n-1 then return "quotients not G minus 1"; fi;
  if b[n] <> z then return "b_{n-1} <> z"; fi;
  K := Filtered(MaximalSubgroupClassReps(G), H -> Index(G, H) = 2);
  if Length(K) <> 1 then return "not exactly one index-2 subgroup"; fi;
  K := K[1];
  if not z in K then return "chi(z) <> 0"; fi;
  if b[2] in K then return "chi(b_1) <> 1"; fi;
  return "ok";
end;
VerifySeqFile := function(fname)
  local s, line, w, r, nok, nbad;
  s := InputTextFile(fname); nok := 0; nbad := 0;
  while true do
    line := ReadLine(s); if line = fail then break; fi;
    w := SplitString(Chomp(line), " ");
    if w[1] <> "SEQ" then continue; fi;
    if Int(w[4]) <> Length(w) - 4 then r := "length field";
    else r := VerifySeqLine(Int(w[2]), Int(w[3]), List(w{[5..Length(w)]}, Int)); fi;
    if r = "ok" then nok := nok + 1; else nbad := nbad + 1; Print("FAIL ", w[2], " ", w[3], ": ", r, "\n"); fi;
  od;
  Print(fname, ": ", nok, " ok, ", nbad, " failed\n");
end;
