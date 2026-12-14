# Method B (independent of A): scan the SmallGroups library directly.
IsBinCyc := function(G)
  local S;
  S := SylowSubgroup(G, 2);
  return Size(S) >= 4 and IsCyclic(S) and Number(Elements(Center(G)), x -> Order(x) = 2) = 1
         and Size(Filtered(Elements(S), x -> Order(x) = 2)) = 1
         and ForAll(ConjugacyClasses(G), c -> Order(Representative(c)) <> 2 or Size(c) = 1);
end;
EnumB := function(lo, hi, outfile)
  local n, i, out, cnt;
  out := OutputTextFile(outfile, false); SetPrintFormattingStatus(out, false);
  cnt := 0;
  for n in [lo..hi] do
    if n mod 4 = 0 then
      for i in [1..NumberSmallGroups(n)] do
        if IsBinCyc(SmallGroup(n, i)) then AppendTo(out, n, " ", i, "\n"); cnt := cnt+1; fi;
      od;
    fi;
  od;
  CloseStream(out);
  return cnt;
end;
# Scan of orders 4, 8, ..., NMAX, skipping orders with more than 30000 groups (256, 512, 768 for NMAX = 1000).
ScanLibrary := function(NMAX, outfile)
  local out, skipped, n, i;
  out := OutputTextFile(outfile, false); SetPrintFormattingStatus(out, false);
  skipped := [];
  for n in [4, 8 .. 4*QuoInt(NMAX, 4)] do
    if NumberSmallGroups(n) > 30000 then Add(skipped, [n, NumberSmallGroups(n)]); continue; fi;
    for i in [1..NumberSmallGroups(n)] do
      if IsBinCyc(SmallGroup(n, i)) then AppendTo(out, n, " ", i, "\n"); fi;
    od;
  od;
  CloseStream(out);
  return skipped;
end;
