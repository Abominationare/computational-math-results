# Method 4 (AI-generated): GAP character tables.
# N_H(a,b) = |H| * sum_chi nu_a(chi) * conj(nu_b(chi)),  nu_a(chi) = (1/|H|) sum_x chi(x^a),
# using GAP's own conjugacy classes, PowerMap and Irr.  H is built as a permutation group on
# r*n points: point (i,k) <-> i*r + k + 1.
GrpH := function(r, p, ev, n)
  local pts, gens, G, blocks, hom, i, rot, sh;
  if n = 0 then return Group(()); fi;
  gens := [];
  # permutations of blocks
  for i in [1..n-1] do
    Add(gens, PermList(Concatenation(List([0..n-1], function(j)
      local t; t := j; if j = i-1 then t := i; elif j = i then t := i-1; fi;
      return List([0..r-1], k -> t*r + k + 1); end))));
  od;
  # colour changes: c -> c+1 on block j (as a cyclic shift of the block)
  rot := function(j, s)
    return PermList(Concatenation(List([0..n-1], function(t)
      if t = j then return List([0..r-1], k -> t*r + ((k + s) mod r) + 1);
      else return List([0..r-1], k -> t*r + k + 1); fi; end)));
  end;
  if r > 1 then
    for i in [1..n-1] do Add(gens, rot(i-1, 1) * rot(i, r-1)); od;
    Add(gens, rot(0, p));
  fi;
  gens := Filtered(gens, g -> g <> ());
  if gens = [] then G := Group(()); else G := Group(gens); fi;
  if ev and n >= 2 then
    blocks := List([0..n-1], t -> [t*r+1..t*r+r]);
    hom := ActionHomomorphism(G, blocks, OnSets);
    G := PreImage(hom, Intersection(Image(hom), AlternatingGroup(n)));
  fi;
  return G;
end;
CountPairs := function(H, a, b)
  local tbl, cs, pa, pb, irr, s, chi, na, nb, o;
  tbl := CharacterTable(H); o := Size(H);
  cs := SizesConjugacyClasses(tbl);
  pa := PowerMap(tbl, a); pb := PowerMap(tbl, b);
  s := 0;
  for chi in Irr(tbl) do
    na := Sum([1..Length(cs)], i -> cs[i] * chi[pa[i]]) / o;
    nb := Sum([1..Length(cs)], i -> cs[i] * chi[pb[i]]) / o;
    s := s + na * ComplexConjugate(nb);
  od;
  return o * s;
end;
RunAll := function(r, p, ev, nmax, emax)
  local n, H, a, b;
  for n in [1..nmax] do
    H := GrpH(r, p, ev, n);
    for a in [1..emax] do for b in [a..emax] do
      Print(r, " ", p, " ", ev, " ", n, " ", a, " ", b, " ", CountPairs(H, a, b), "\n");
    od; od;
  od;
end;
