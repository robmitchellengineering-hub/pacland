import PacketGround
import YM.Ground.Compress

/-! Separation needs only a spread and a resolution. In particular the
instance search for the operator algebra never sees a Final witness. -/
set_option autoImplicit false
set_option maxHeartbeats 1600000
noncomputable section
namespace YangMills.Pacland
open YM YM.OS YM.Word

variable {G : Gauge} {R : Register G} {S : Table R} {V : Chamber S timeAxis}

theorem packet_cover (P : Spread V) (hs : Ground.Steady V) :
    ∀ a ∈ P.generators, ∃ u : {w : R.Word // distinct w},
      (Ground.M P u.val u.property).val = a := by
  intro a ha
  obtain ⟨w,d,hw,eq⟩ := ha
  refine ⟨⟨w,hw.2.1.1⟩, ?_⟩
  exact (congrArg Subtype.val (Ground.spots P hs hw)).trans eq.symm

theorem resolution_sep (P : Spread V) (Z : P.Resolution)
    (hs : Ground.Steady V) (hz : Z.Out) (i j : Z.X) (hne : i ≠ j) :
    ∃ u : {w : R.Word // distinct w},
      Z.character i (Ground.M P u.val u.property) ≠
      Z.character j (Ground.M P u.val u.property) :=
  Packet.sep_indexed (A := V.VacuumOp) (I := Z.X)
    (W := {w : R.Word // distinct w}) P.generators
    (fun u => Ground.M P u.val u.property) (packet_cover P hs)
    Z.character hz.onto.injective hz.values i j hne

#print axioms packet_cover
#print axioms resolution_sep
end YangMills.Pacland
