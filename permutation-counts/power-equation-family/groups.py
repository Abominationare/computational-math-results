# Group specifications used throughout: name -> (r, p, even)
GROUPS = {
    "S":  (1, 1, False),  # symmetric group S_n
    "A":  (1, 1, True),   # alternating group A_n
    "B":  (2, 1, False),  # hyperoctahedral group B_n = Z_2 wr S_n (signed permutations)
    "D":  (2, 2, False),  # Weyl group D_n (even number of sign changes)
    "G3": (3, 1, False),  # Z_3 wr S_n = G(3,1,n)
    "G4": (4, 1, False),  # Z_4 wr S_n = G(4,1,n)
}
EMAX = 10
