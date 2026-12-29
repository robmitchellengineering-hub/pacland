import Construction
import A1Public

/- Retain the data discarded in Solution.lean. There is no gap hypothesis
   in this theorem. It exposes the exact readings to be compared. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland
open YM YM.Spec YM.OPE.Orbits YM.Nonperturbative

theorem constructed_readings (g : GaugeGroup) (hg : g.IsSimple) :
    ∃ C : YM.Family g.core, C.Makes ∧ WilsonRegularity (wilsonFamily C) ∧
      ∀ p : Extraction.Order, ∃ (q : Extraction.Order) (S : Table C.book)
        (F : Final C (p.refine q) S) (L : EveryPhase.Almanac F)
        (Q : Reader F.sector.derivatives F.sector.turns F.room.kernel.spin),
        (hierarchy F Q).Properties (p.refine q).per ∧
        (hierarchy F Q).Contacts ∧
        (Extraction.Order.mk Extraction.Sequence.full (p.refine q).per).Ordered C S ∧
        FullVolume.PositionsUV C Extraction.Sequence.full ∧ Spec.Calibrated C ∧
        Independent.Core.{0,0} (GaugeGroup.coreSimple hg) F L Q ∧
        Headline.Reconstruction F L ∧
        (∀ w : Word (hierarchy F Q), ∀ n : ℕ,
          reading (hierarchy F Q) w n = phaseDrop F L w n F.α.atPoint) := by
  obtain ⟨C, _, makes, reg, orders⟩ := YangMills.constructed.{0,0} g hg 1 zero_lt_one
  refine ⟨C, makes, reg, ?_⟩
  intro p
  obtain ⟨q, S, F, L, Q, _, _, props, contacts, ordered, uv, cal, core, recon, _⟩ :=
    orders p
  exact ⟨q, S, F, L, Q, props, contacts, ordered, uv, cal, core, recon,
    reading_on_selected F L Q props⟩

#print axioms constructed_readings
end YangMills.Pacland
