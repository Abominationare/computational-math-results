# Independent verifier (GAP). Reads certificate lines
#   FOUND n i PROP len e_1 ... e_len
# where e_k is a 0-based index into AsSSortedList(SmallGroup(n,i)).
# Checks the definitions of Javaheri, arXiv:2511.19285 v2, Def. 1.1, directly with
# GAP's own multiplication in SmallGroup(n,i). Does not use the exported tables.
VerifyLine := function(n, i, prop, seq)
  local G, L, g, m, A, der, k, prev, cnt, ok;
  G := SmallGroup(n, i); L := AsSSortedList(G);
  g := List(seq, k -> L[k+1]); m := Length(g);
  if prop in ["DS", "DH"] then A := ShallowCopy(L);
  else A := Filtered(L, x -> x <> One(G)); fi;
  if m <> 2*Length(A) then return "bad length"; fi;
  # every element of A exactly twice in g
  for k in A do if Number(g, x -> x = k) <> 2 then return "g not in P2(A)"; fi; od;
  if prop = "DS" then
    if g[1] <> One(G) then return "g1 <> 1"; fi;
    der := Concatenation([g[1]], List([2..m], k -> g[k-1]^-1 * g[k]));
  elif prop = "DR" then
    der := List([1..m], function(k) if k = 1 then prev := g[m]; else prev := g[k-1]; fi;
                                    return prev^-1 * g[k]; end);
  else  # DH, DSH: cyclic products g_{k-1} g_k
    der := List([1..m], function(k) if k = 1 then prev := g[m]; else prev := g[k-1]; fi;
                                    return prev * g[k]; end);
  fi;
  for k in A do if Number(der, x -> x = k) <> 2 then return "derived not in P2(A)"; fi; od;
  if Length(der) <> 2*Length(A) then return "derived length"; fi;
  return "ok";
end;
VerifyFile := function(fname)
  local s, line, w, n, i, prop, seq, r, nok, nbad;
  s := InputTextFile(fname); nok := 0; nbad := 0;
  while true do
    line := ReadLine(s);
    if line = fail then break; fi;
    w := SplitString(Chomp(line), " ");
    if w[1] <> "FOUND" then Print("NOT A CERTIFICATE: ", line, "\n"); nbad := nbad + 1; continue; fi;
    n := Int(w[2]); i := Int(w[3]); prop := w[4];
    seq := List(w{[6..Length(w)]}, Int);
    if Int(w[5]) <> Length(seq) then r := "length field mismatch"; else r := VerifyLine(n, i, prop, seq); fi;
    if r = "ok" then nok := nok + 1; else nbad := nbad + 1; Print("FAIL ", n, " ", i, " ", prop, ": ", r, "\n"); fi;
  od;
  Print(fname, ": ", nok, " ok, ", nbad, " failed\n");
end;
# Coverage: every SmallGroup(n,i), lo<=n<=hi, has an accepted certificate for each property.
CheckCoverage := function(fname, lo, hi)
  local s, line, w, have, n, i, p, missing;
  have := []; s := InputTextFile(fname);
  while true do
    line := ReadLine(s); if line = fail then break; fi;
    w := SplitString(Chomp(line), " ");
    if w[1] = "FOUND" then AddSet(have, [Int(w[2]), Int(w[3]), w[4]]); fi;
  od;
  missing := 0;
  for n in [lo..hi] do for i in [1..NrSmallGroups(n)] do for p in ["DS","DR","DH","DSH"] do
    if not [n,i,p] in have then missing := missing + 1; Print("MISSING ", n, " ", i, " ", p, "\n"); fi;
  od; od; od;
  Print("coverage ", lo, "..", hi, ": ", Sum([lo..hi], NrSmallGroups), " groups, ", missing, " missing\n");
end;
