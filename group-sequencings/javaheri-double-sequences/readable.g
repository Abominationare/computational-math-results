# Print certificates for the non-abelian groups with a cyclic non-trivial Sylow 2-subgroup
# (the groups that fail the Hall-Paige condition) with elements written as GAP pc words.
s := InputTextFile("certificates_4_64.txt");
out := OutputTextFile("certificates_non_HP_readable.txt", false);
SetPrintFormattingStatus(out, false);
AppendTo(out, "# Elements are pc words in the generators f1, f2, ... of SmallGroup(n,i) in GAP 4.12.1 / SmallGrp 1.5.3; <identity> is the identity.\n");
while true do
  line := ReadLine(s); if line = fail then break; fi;
  w := SplitString(Chomp(line), " ");
  n := Int(w[2]); i := Int(w[3]); G := SmallGroup(n,i); S := SylowSubgroup(G,2);
  if IsAbelian(G) or Size(S) = 1 or not IsCyclic(S) then continue; fi;
  L := AsSSortedList(G);
  AppendTo(out, "SmallGroup(", n, ",", i, ") = ", StructureDescription(G), "  ", w[4], ":  ",
    JoinStringsWithSeparator(List(w{[6..Length(w)]}, k -> String(L[Int(k)+1])), ", "), "\n");
od;
CloseStream(out); QUIT;
