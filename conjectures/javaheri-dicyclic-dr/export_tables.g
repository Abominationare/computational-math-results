# Cayley tables of the groups listed in maps.txt with n <= MAXN, in the format of export.g (one file per group).
s := InputTextFile("maps.txt"); Exec("mkdir -p tables");
while true do
  line := ReadLine(s); if line = fail then break; fi;
  w := SplitString(Chomp(line), " "); n := Int(w[2]); i := Int(w[3]);
  if n > MAXN then continue; fi;
  G := SmallGroup(n, i); L := AsSSortedList(G);
  out := OutputTextFile(Concatenation("tables/", String(n), "_", String(i), ".txt"), false); SetPrintFormattingStatus(out, false);
  AppendTo(out, "G ", n, " ", i, " ", Position(L, One(G))-1, " 0 false false Dic", n, "\n");
  for a in L do AppendTo(out, JoinStringsWithSeparator(List(L, b -> String(Position(L, a*b)-1)), " "), "\n"); od;
  CloseStream(out);
od; QUIT;
