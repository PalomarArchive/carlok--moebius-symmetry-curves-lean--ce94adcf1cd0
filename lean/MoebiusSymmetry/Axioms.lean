module

public import MoebiusSymmetry.Statements
public import MoebiusSymmetry.SharpStatements
public import MoebiusSymmetry.CountStatements
public import MoebiusSymmetry.SmallStatements
public import MoebiusSymmetry.AxialStatements
public import MoebiusSymmetry.HorizStatements
public import MoebiusSymmetry.TableStatements
public import MoebiusSymmetry.DegreeStatements
public import MoebiusSymmetry.MainTheorem

@[expose] public section

/-! Prints the axioms of the main theorem, of the M1 to M6 results and of the Theorem 21 arithmetic at
build time. -/

#print axioms MoebiusSymmetry.Main.sharp_four_n_bound
#print axioms MoebiusSymmetry.support_symm_of_dagger
#print axioms MoebiusSymmetry.lemma1_supp
#print axioms MoebiusSymmetry.lemma2_long
#print axioms MoebiusSymmetry.lemma3_norefl
#print axioms MoebiusSymmetry.sharp_standing
#print axioms MoebiusSymmetry.sharp_dagger
#print axioms MoebiusSymmetry.sharp_realLocus_infinite
#print axioms MoebiusSymmetry.sharp_rotate
#print axioms MoebiusSymmetry.sharp_antiSwap
#print axioms MoebiusSymmetry.sharp_group_card
#print axioms MoebiusSymmetry.sharp_group_preserves
#print axioms MoebiusSymmetry.sharp_group_holomorphic
#print axioms MoebiusSymmetry.theorem4_short
#print axioms MoebiusSymmetry.theorem4_long
#print axioms MoebiusSymmetry.cor6_no_odd_rotation
#print axioms MoebiusSymmetry.cor6_odd_order_holomorphic
#print axioms MoebiusSymmetry.cor6_no_polyhedral
#print axioms MoebiusSymmetry.cor6_bound
#print axioms MoebiusSymmetry.lemma14_3
#print axioms MoebiusSymmetry.lemma14_4
#print axioms MoebiusSymmetry.lemma15_phase
#print axioms MoebiusSymmetry.lemma16_swap
#print axioms MoebiusSymmetry.thm17_CN
#print axioms MoebiusSymmetry.thm17_DN
#print axioms MoebiusSymmetry.thm17_reflections
#print axioms MoebiusSymmetry.thm17_CNh
#print axioms MoebiusSymmetry.thm17_S2N
#print axioms MoebiusSymmetry.thm17_DNh_parity
#print axioms MoebiusSymmetry.thm20_S4
#print axioms MoebiusSymmetry.thm20_D2h
#print axioms MoebiusSymmetry.thm10_table
#print axioms MoebiusSymmetry.thm21_deg34
#print axioms MoebiusSymmetry.thm21_I_list
#print axioms MoebiusSymmetry.thm21_Ih_list
