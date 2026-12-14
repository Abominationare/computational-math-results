# Counts the groups in groups_le_1000.txt by type (abelian, Dic_4m, other). AI-generated (Claude).
cnt := rec(abelian := 0, dic := 0, other := 0, otherS4 := 0, otherS8plus := 0, directHxC := 0);
s := InputTextFile("groups_le_1000.txt");
while true do
  line := ReadLine(s); if line = fail then break; fi;
  w := List(SplitString(Chomp(line), " "), Int); G := SmallGroup(w[1], w[2]);
  S := SylowSubgroup(G, 2);
  if IsAbelian(G) then cnt.abelian := cnt.abelian + 1;
  else
    D := DerivedSubgroup(G);
    if Size(S) = 4 and Size(D) = w[1]/4 and IsCyclic(D) and Size(Centre(G)) = 2 then cnt.dic := cnt.dic + 1;
    else
      cnt.other := cnt.other + 1;
      if Size(S) = 4 then cnt.otherS4 := cnt.otherS4 + 1; else cnt.otherS8plus := cnt.otherS8plus + 1; fi;
      # direct product (odd-order group) x (cyclic 2-group)?  iff the Sylow 2-subgroup is central
      if IsSubset(Centre(G), S) then cnt.directHxC := cnt.directHxC + 1; fi;
    fi;
  fi;
od;
Print(cnt, "\n"); QUIT;
