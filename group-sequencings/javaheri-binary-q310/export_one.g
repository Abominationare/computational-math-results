# Export the Cayley table of SmallGroup(n,i) in the repository's tables.txt format
# (element k = AsSSortedList(G)[k+1], T[a][b] = index of a*b), via the right regular action.
ExportOne := function(n, i, fname)
  local G, L, hom, cols, out, a, S;
  G := SmallGroup(n, i); L := AsSSortedList(G);
  hom := ActionHomomorphism(G, L, OnRight);
  cols := List(L, b -> ListPerm(Image(hom, b), n));   # cols[b][a] = position of a*b
  S := SylowSubgroup(G, 2);
  out := OutputTextFile(fname, false); SetPrintFormattingStatus(out, false);
  AppendTo(out, "G ", n, " ", i, " ", Position(L, One(G))-1, " ",
    Number([1..n], k -> L[k]^-1 = L[k]), " ", IsAbelian(G), " ", Size(S)=1 or not IsCyclic(S), " x\n");
  for a in [1..n] do
    AppendTo(out, JoinStringsWithSeparator(List([1..n], b -> String(cols[b][a]-1)), " "), "\n");
  od;
  CloseStream(out);
end;
