# Export multiplication tables of SmallGroup(n,i) for 4<=n<=MAXN.
# Element k (0-based) is AsSSortedList(G)[k+1]. Table entry T[a][b] = index of a*b.
MAXN := 64;
out := OutputTextFile("tables.txt", false);
SetPrintFormattingStatus(out, false);
for n in [4..MAXN] do
  for i in [1..NrSmallGroups(n)] do
    G := SmallGroup(n,i);
    L := AsSSortedList(G);
    S := SylowSubgroup(G,2);
    hp := Size(S)=1 or not IsCyclic(S);
    AppendTo(out, "G ", n, " ", i, " ", Position(L,One(G))-1, " ",
      Number([1..n], k -> L[k]^-1 = L[k]), " ",
      IsAbelian(G), " ", hp, " ", ReplacedString(StructureDescription(G)," ",""), "\n");
    for a in L do
      AppendTo(out, JoinStringsWithSeparator(List(L, b -> String(Position(L,a*b)-1)), " "), "\n");
    od;
  od;
od;
CloseStream(out);
QUIT;
