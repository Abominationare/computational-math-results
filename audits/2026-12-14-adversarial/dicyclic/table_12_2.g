# Cayley table of SmallGroup(12,2) (not Dic_12), for the wrong-group-id test
G := SmallGroup(12,2);; L := AsSSortedList(G);;
out := OutputTextFile("tables/12_2.txt", false);; SetPrintFormattingStatus(out, false);;
AppendTo(out, "G 12 2 ", Position(L, One(G))-1, " 0 x x x\n");;
for a in L do AppendTo(out, JoinStringsWithSeparator(List(L, b -> String(Position(L, a*b)-1)), " "), "\n"); od;;
CloseStream(out);; QUIT;
