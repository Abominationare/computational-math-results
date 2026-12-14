# For odd m in [3..MAXM]: find SmallGroup(4m, i) isomorphic to Dic_{4m} and output the position (0-based, in
# AsSSortedList) of a^j b^e for j = 0..2m-1, e = 0,1, where a, b satisfy a^(2m) = 1, b^2 = a^m, b^-1 a b = a^-1 and
# generate the group (so the group is a quotient of Dic_{4m} of the same order, hence isomorphic to it).
# Output lines: "MAP n i idx(a^0) idx(a^0 b) idx(a^1) idx(a^1 b) ..."
FindDic := function(G, m)
  local L, a, b, Ca, cands;
  L := AsSSortedList(G);
  for a in Filtered(L, x -> Order(x) = 2*m) do
    Ca := Group(a);
    b := First(L, y -> y^2 = a^m and y^-1*a*y = a^-1 and not y in Ca);
    if b <> fail and Size(Group(a, b)) = Size(G) then return [L, a, b]; fi;
  od;
  return fail;
end;
out := OutputTextFile("maps.txt", false); SetPrintFormattingStatus(out, false);
for m in [3,5..MAXM] do
  n := 4*m; found := false;
  if not SmallGroupsAvailable(n) then Print("LIBRARY NOT AVAILABLE ", n, "\n"); continue; fi;
  for i in [1..NrSmallGroups(n)] do
    G := SmallGroup(n, i);
    if IsAbelian(G) or not IsCyclic(SylowSubgroup(G, 2)) then continue; fi;
    r := FindDic(G, m);
    if r <> fail then
      AppendTo(out, "MAP ", n, " ", i, " ", JoinStringsWithSeparator(List(Cartesian([0..2*m-1],[0,1]), p -> String(Position(r[1], r[2]^p[1]*r[3]^p[2]) - 1)), " "), "\n");
      found := true; break;
    fi;
  od;
  if not found then Print("NOT FOUND ", n, "\n"); fi;
od;
CloseStream(out); QUIT;
