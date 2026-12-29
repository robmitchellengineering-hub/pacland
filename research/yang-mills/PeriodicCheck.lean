import PaclandProof.QM.YM4DMillennium

/- The time axis here is coordinate zero. This checks only a literal
   identification with a diagonal Euclidean return at fixed positive beta. -/
namespace QM
noncomputable def axisReturn (β t : ℝ) : ℝ :=
  twoPoint4_from_transferKernel β (fun i => if i = 0 then t else 0) 0

theorem axisReturn_revival {β : ℝ} (hb : 0 < β) :
    axisReturn β Real.pi < axisReturn β (2 * Real.pi) := by
  unfold axisReturn
  rw [twoPoint4_from_transferKernel_eq, twoPoint4_from_transferKernel_eq]
  unfold twoPoint4 wilsonHeatKernel4
  apply Real.exp_lt_exp.mpr
  simp [Fin.sum_univ_succ, Real.cos_pi, Real.cos_two_pi]
  <;> linarith

theorem axisReturn_no_heat {β : ℝ} (hb : 0 < β) (R : ℝ → ℝ)
    (h : AntitoneOn R (Set.Ici 0)) (b : ℝ) :
    ¬ ∀ t : ℝ, 0 ≤ t → R t = axisReturn β t - b := by
  intro e
  have hp := Real.pi_pos
  have hn : 0 ≤ 2 * Real.pi := by positivity
  have hh := h (Set.mem_Ici.mpr hp.le) (Set.mem_Ici.mpr hn) (by linarith)
  rw [e _ hp.le, e _ hn] at hh
  linarith [axisReturn_revival hb]

#print axioms axisReturn_no_heat
end QM
