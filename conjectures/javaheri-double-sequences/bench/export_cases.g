# Writes tables/<n>_<i>.txt (same format as export.g) for one group; used by run_bench.sh.
ExpT := function(n, i)
  local G, L, out, a, f;
  f := Concatenation("tables/", String(n), "_", String(i), ".txt");
  if IsExistingFile(f) then return; fi;
  G := SmallGroup(n,i);; L := AsSSortedList(G);;
  out := OutputTextFile(f, false);; SetPrintFormattingStatus(out, false);;
  AppendTo(out, "G ", n, " ", i, " ", Position(L,One(G))-1, " 0 ", IsAbelian(G), " x ", n, "_", i, "\n");;
  for a in L do AppendTo(out, JoinStringsWithSeparator(List(L, b -> String(Position(L,a*b)-1)), " "), "\n"); od;
  CloseStream(out);
end;;
