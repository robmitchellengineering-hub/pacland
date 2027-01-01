import PlantBarycenter
import PacketGround
import PacketHeat
import YM.Ground.Permute

/-! Specialization for native replay. No decay input in the packet construction. -/
set_option autoImplicit false
set_option maxHeartbeats 1600000
noncomputable section
namespace YangMills.Pacland
open YM YM.Spec YM.OPE.Orbits YM.Nonperturbative YM.OS YM.Word
open MeasureTheory Filter
open scoped Topology InnerProductSpace NNReal

variable {g : GaugeGroup} {C : Family g.core} {p : Extraction.Order} {S : Table C.book}
variable (F : Final C p S) (L : EveryPhase.Almanac F)
variable (Q : Reader F.sector.derivatives F.sector.turns F.room.kernel.spin)

def packetLetter (u : Row.Core C.book) : C(F.α.space.X,ℂ) :=
  ⟨fun i => F.α.space.character i (Ground.M F.α.unselected u.val u.property),
    F.phase.phase.decomposition.weak _⟩

theorem packet_sep (i j : F.α.space.X) (hne : i ≠ j) :
    ∃ u, packetLetter F u i ≠ packetLetter F u j := by
  by_contra! h
  apply hne
  apply F.phase.phase.decomposition.onto.injective
  apply Packet.sep_slots F.α.unselected.generators _ _
    (F.phase.phase.decomposition.values i) (F.phase.phase.decomposition.values j)
  rintro _ ⟨w,d,hw,rfl⟩
  have hh := h ⟨w,hw.2.1.1⟩
  change F.α.space.character i (Ground.M F.α.unselected w hw.2.1.1) =
    F.α.space.character j (Ground.M F.α.unselected w hw.2.1.1) at hh
  rw [Ground.spots F.α.unselected F.phase.phase.still hw] at hh
  exact hh

theorem packet_adj (u : Row.Core C.book) :
    ∃ v, packetLetter F v = star (packetLetter F u) := by
  let P := F.α.unselected
  let a := Ground.M P u.val u.property
  have ha : a.val ∈ P.generators := by
    let t := Spread.Resolution.place_exists u.property
    exact ⟨_,_,t.choose_spec.choose_spec,rfl⟩
  obtain ⟨w,d,h,eq⟩ := Ground.star_mem P F.room.kernel _ ha
  have hstar : Ground.M P w h.2.1.1 = star a := by
    rw [Ground.spots P F.phase.phase.still h]
    exact Subtype.ext eq.symm
  refine ⟨⟨w,h.2.1.1⟩,?_⟩
  ext1 i
  change F.α.space.character i (Ground.M P w h.2.1.1) = star (F.α.space.character i a)
  rw [hstar,map_star]

def packetPair {G : Gauge} {R : Register G}
    (u v : Future R timeAxis) (n : ℕ) : Row.Core R :=
  ⟨pairWord u v (tick n),pairWord_distinct u v (tick n)⟩

theorem packet_pair_eval (i : F.α.space.X) (u v : Future C.book timeAxis) (k : ℕ) :
    packetLetter F (packetPair u v k) i = plantPair F L u v (tick k) i := by
  rw [plantPair_word]
  exact (Cluster.track F.α.unselected _ (pairWord_distinct u v (tick k)) i
    (F.phase.phase.chosen i)).symm

def packetTrain {G : Gauge} {R : Register G} (z : ℂ) (l : List (Row.Core R)) : Train R :=
  ⟨Packet.ride 0 l,Packet.ride_line 0 l,z⟩

theorem packet_read (z : ℂ) (l : List (Row.Core C.book)) :
    trainValue F (packetTrain z l) =
      (z * ∫ i, Packet.mono (packetLetter F) l i ∂F.α.space.μ).re := by
  have h (i : F.α.space.X) (q : List (Row.Core C.book)) :
      F.α.space.character i (Ground.starU F.α.unselected q) =
        Packet.mono (packetLetter F) q i := by
    induction q with
    | nil => simp [Ground.starU,Packet.mono]
    | cons a q ih =>
      change F.α.space.character i (Ground.M _ a.val a.property * Ground.starU _ q) =
        packetLetter F a i * Packet.mono (packetLetter F) q i
      rw [map_mul,ih] <;> rfl
  change (z * ∫ i, F.α.space.character i
    (Ground.starU F.α.unselected ((Packet.ride 0 l).map Prod.fst)) ∂F.α.space.μ).re = _
  rw [Packet.ride_fst]
  simp_rw [h]

theorem packet_hit (w : Word (hierarchy F Q)) (n : ℕ) (ε : ℝ) (he : 0 < ε)
    (i : F.α.space.X) :
    ∃ b, |(Packet.ev (packetLetter F) (Packet.diff (packetPair (R := C.book)) n b) i).re -
      phaseDrop F L w n i| < ε := by
  let V := L.chambers i
  have hh := Packet.hit_dense (packetLetter F) (packetPair (R := C.book)) n i V.GNS.plant
    V.GNS.whole (fun k => V.flow.E (tick k)) (packet_pair_eval F L i)
    (L.J i ((L.actors i).operators.vector w)) ε he
  unfold phaseDrop phaseReturn EveryPhase.bHeat
  simp only [ContinuousLinearMap.comp_apply,ContinuousLinearMap.adjoint_inner_right]
  exact hh

/-- Keep the square, finite preparations, whole reflected pair, and exact
normalization available for any signed estimate on these lists. -/
def PacketOrigin (n j : ℕ) (ts : List (Train C.book)) : Prop :=
  ∃ (v : Row.Core C.book → Row.Core C.book)
    (_ : ∀ u, packetLetter F (v u) = star (packetLetter F u))
    (s : Finset (Packet.Prep (Future C.book timeAxis))) (a : s → Packet.Poly (Row.Core C.book)),
    ts = Packet.issue (packetTrain (R := C.book)) (selectorMass (hierarchy F Q) j)
      (Packet.compile (packetPair (R := C.book)) n v s a)

theorem native_packets :
    ∃ packets : Word (hierarchy F Q) → ℕ → ℕ → List (Train C.book),
      (∀ w n j, PacketOrigin F Q n j (packets w n j)) ∧ PacketBudget F L Q packets := by
  classical
  letI := F.phase.phase.decomposition.normalized
  letI := F.phase.phase.decomposition.support
  choose v hv using packet_adj F
  have build (w : Word (hierarchy F Q)) (n j : ℕ) :
      ∃ ts, PacketOrigin F Q n j ts ∧
        |(ts.map (trainValue F)).sum * selectorMass (hierarchy F Q) j -
          numerator (hierarchy F Q) (nativeData F L Q) w n j| ≤
          (1 / ((j : ℝ)+1)) * selectorMass (hierarchy F Q) j := by
    let ε := 1 / ((j : ℝ)+1)
    have he : 0 < ε := by unfold ε; positivity
    obtain ⟨s,a,ha⟩ := Packet.packet_budget (packetLetter F) (packetPair (R := C.book)) n F.α.space.μ
      (packetTrain (R := C.book)) (trainValue F) v hv (packet_sep F) (packet_read F)
      (phaseDrop F L w n) (phaseDrop_cont F L w n)
      (fun i => tent F.α.atPoint j i ^ 2) ((tent_cont F.α.atPoint j).pow 2)
      (fun _ => sq_nonneg _) (tent_mass F.α.space.μ F.α.atPoint j) ε he
      (packet_hit F L Q w n (ε/2) (half_pos he))
    exact ⟨_,⟨v,hv,s,a,rfl⟩,ha⟩
  choose packets origin bound using build
  exact ⟨packets,origin,fun w n => Eventually.of_forall (bound w n)⟩

theorem native_packet_samples :
    ∃ (packets : Word (hierarchy F Q) → ℕ → ℕ → List (Train C.book))
      (xs : Samples (hierarchy F Q)),
      (∀ w n j, PacketOrigin F Q n j (packets w n j)) ∧
      (∀ w n j, List.Forall₂ (trainOrigin (C := C)) (packets w n j) (xs w n j)) ∧
      A22For F L Q xs := by
  obtain ⟨ps,hp,h⟩ := native_packets F L Q
  obtain ⟨xs,ho,ha⟩ := native_samples F L Q ps h
  exact ⟨ps,xs,hp,ho,ha⟩

/-- WordDecay can take future words as its common index type. -/
theorem plant_hd (i : F.α.space.X) :
    Dense (Submodule.span ℂ (Set.range (L.chambers i).GNS.plant) : Set (L.chambers i).H) :=
  (L.chambers i).GNS.dense

theorem plant_hs (i : F.α.space.X) (t : ℝ≥0) :
    IsSelfAdjoint ((L.chambers i).flow.E t) ∧
    spectrum ℝ ((L.chambers i).flow.E t) ⊆ Set.Icc 0 1 :=
  Packet.heat_spectrum _ (L.chambers i).flow.time (L.chambers i).flow.sym
    (L.chambers i).flow.shrinks t

#print axioms packet_sep
#print axioms packet_adj
#print axioms packet_read
#print axioms packet_hit
#print axioms native_packets
#print axioms native_packet_samples
#print axioms plant_hd
#print axioms plant_hs
end YangMills.Pacland
