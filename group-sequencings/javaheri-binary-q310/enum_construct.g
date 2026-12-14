# Method A for the list of groups. AI-generated (Claude).
# Method A: build every binary group with cyclic Sylow 2-subgroup of order 2^k >= 4 and |G| <= NMAX
# as M x| C_{2^k} (M odd order, generator acting by a with a^(2^(k-1)) = 1), identify with IdGroup.
EnumA := function(NMAX, outfile)
  local C, ids, m, M, A, iso, P, cls, k, a, c, G, id, out;
  ids := [];
  m := 1;
  while 4*m <= NMAX do
    for M in AllSmallGroups(m) do
      A := AutomorphismGroup(M);
      iso := IsomorphismPermGroup(A);
      P := Image(iso);
      cls := List(ConjugacyClasses(P), Representative);
      k := 2;
      while 2^k*m <= NMAX do
        for c in cls do
          if IsOne(c^(2^(k-1))) then
            a := PreImagesRepresentative(iso, c);
            C := CyclicGroup(2^k);
            G := SemidirectProduct(C, GroupHomomorphismByImages(C, A, [MinimalGeneratingSet(C)[1]], [a]), M);
            if Size(G) = 512 then Assert(0, IsCyclic(G)); Add(ids, [512, 1]);
            else Add(ids, IdGroup(G)); fi;
          fi;
        od;
        k := k+1;
      od;
    od;
    m := m+2;
  od;
  ids := Set(ids);
  out := OutputTextFile(outfile, false); SetPrintFormattingStatus(out, false);
  for id in ids do AppendTo(out, id[1], " ", id[2], "\n"); od;
  CloseStream(out);
  return Length(ids);
end;
