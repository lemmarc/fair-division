import Mathlib.Data.Fin.Tuple.Sort
import Mathlib.Data.Fintype.Perm
import Mathlib.Data.Finset.Max
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Fin

namespace FiveGoods

open Finset
abbrev Agent := Fin 3
abbrev Good := Fin 5
abbrev Alloc := Good → Agent

def bundle (a : Alloc) (i : Agent) : Finset Good :=
  univ.filter fun g => a g = i

variable {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]
abbrev Row (K : Type*) := Good → K

def val (u : Row K) (b : Finset Good) : K := ∑ g ∈ b, u g

def sameOrder (u w : Row K) : Prop :=
  ∀ b c, val u b ≤ val u c ↔ val w b ≤ val w c

def ef1At (a : Alloc) (i j : Agent) (u : Row K) : Prop :=
  val u (bundle a j) ≤ val u (bundle a i) ∨
    ∃ g ∈ bundle a j, val u ((bundle a j).erase g) ≤ val u (bundle a i)

def efficient (a : Alloc) (v : Agent → Row K) : Prop :=
  ¬∃ b : Alloc, (∀ i, val (v i) (bundle a i) ≤ val (v i) (bundle b i)) ∧
    (∃ i, val (v i) (bundle a i) < val (v i) (bundle b i))

def expected (m : Alloc → K) (u : Row K) (j : Agent) : K :=
  ∑ a, m a * val u (bundle a j)

def fairLottery (p : Alloc → K) (v : Agent → Row K) : Prop :=
  (∀ a, 0 ≤ p a) ∧ (∑ a, p a) = 1 ∧
    (∀ i j, i ≠ j → expected p (v i) j ≤ expected p (v i) i) ∧
    (∀ a, 0 < p a → (∀ i j, i ≠ j → ef1At a i j (v i)) ∧ efficient a v)

def passesPO (a : Alloc) (rep : Agent → Row K → Prop) : Prop :=
  ∀ b : Alloc, (∃ i, ∀ u, rep i u → val u (bundle b i) < val u (bundle a i)) ∨
    (∀ i u, rep i u → val u (bundle b i) ≤ val u (bundle a i))

omit [LinearOrder K] [IsStrictOrderedRing K] in
private theorem expand {d : ℕ} (c : Fin d → K) (r : Fin d → Row K)
    (m : Alloc → K) (u : Row K) (h : ∀ g, u g = ∑ z, c z * r z g) (j : Agent) :
    expected m u j = ∑ z, c z * expected m (r z) j := by
  have step (S : Finset Good) : val u S = ∑ z, c z * val (r z) S := by
    unfold val
    simp only [h, mul_sum]
    rw [sum_comm]
  unfold expected
  simp only [step, mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro z _
  apply sum_congr rfl
  intro a _
  exact mul_left_comm _ _ _

omit [LinearOrder K] [IsStrictOrderedRing K] in
private theorem scale (m : Alloc → K) (t : K) (u : Row K) (j : Agent) :
    expected (fun a => t * m a) u j = t * expected m u j := by
  simp only [expected, mul_sum, mul_assoc]

theorem leaf {d : Agent → ℕ} (v : Agent → Row K) (_nonnegative : ∀ i g, 0 ≤ v i g)
    (rep : Agent → Row K → Prop) (selected : ∀ i, ∃ u, rep i u ∧ sameOrder u (v i))
    (r : (i : Agent) → Fin (d i) → Row K) (c : (i : Agent) → Fin (d i) → K)
    (hc : ∀ i z, 0 ≤ c i z) (hcone : ∀ i g, v i g = ∑ z, c i z * r i z g)
    (m : Alloc → K) (hm : ∀ a, 0 ≤ m a) (ht : 0 < ∑ a, m a)
    (hex : ∀ i j, i ≠ j → ∀ z, expected m (r i z) j ≤ expected m (r i z) i)
    (hef : ∀ a, 0 < m a → ∀ i j, i ≠ j → ∀ u, rep i u → ef1At a i j u)
    (hpo : ∀ a, 0 < m a → passesPO a rep) :
    fairLottery (fun a => (∑ b, m b)⁻¹ * m a) v := by
  have pos := inv_pos.mpr ht
  refine ⟨fun a => mul_nonneg pos.le (hm a), ?_, ?_, ?_⟩
  · rw [← mul_sum, inv_mul_cancel₀ ht.ne']
  · intro i j hij
    rw [scale, scale]
    apply mul_le_mul_of_nonneg_left _ pos.le
    rw [expand (c i) (r i) m (v i) (hcone i) j, expand (c i) (r i) m (v i) (hcone i) i]
    exact sum_le_sum (fun z _ => mul_le_mul_of_nonneg_left (hex i j hij z) (hc i z))
  · intro a ha
    have ma : 0 < m a := by
      by_contra bad
      have hz : m a = 0 := le_antisymm (le_of_not_gt bad) (hm a)
      exact (ne_of_gt ha) (by simp only [hz, mul_zero])
    constructor
    · intro i j hij
      obtain ⟨u, hu, ho⟩ := selected i
      rcases hef a ma i j hij u hu with h | ⟨g, hg, h⟩
      · exact Or.inl ((ho _ _).mp h)
      · exact Or.inr ⟨g, hg, (ho _ _).mp h⟩
    · rintro ⟨b, hw, i, hi⟩
      rcases hpo a ma b with ⟨k, hl⟩ | hn
      · obtain ⟨u, hu, ho⟩ := selected k
        exact (not_le_of_gt (hl u hu)) ((ho _ _).mpr (hw k))
      · obtain ⟨u, hu, ho⟩ := selected i
        exact (not_le_of_gt hi) ((ho _ _).mp (hn i u hu))

#print Agent
#print Good
#print Alloc
#print Row
#print bundle
#print val
#print sameOrder
#print ef1At
#print efficient
#print expected
#print fairLottery
#print passesPO
#check @leaf
#print axioms leaf

end FiveGoods

namespace FiveGoods

open Finset
variable {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]

abbrev Cuts := Agent → Finset Good → Finset Good → Prop
abbrev Region (K : Type*) := (Agent → Row K) → Prop

def directPO {d : Agent → ℕ} (a : Alloc) (r : (i : Agent) → Fin (d i) → Row K)
    (cuts : Cuts) : Prop :=
  ∀ b : Alloc,
    (∀ i z, val (r i z) (bundle b i) ≤ val (r i z) (bundle a i)) ∨
    (∃ i S T, cuts i S T ∧
      (∀ z, val (r i z) (bundle b i) ≤ val (r i z) (bundle a i)) ∧
      (∀ z, val (r i z) (bundle a i) ≤ val (r i z) (bundle b i) →
        val (r i z) T ≤ val (r i z) S))

def directEF1 {d : Agent → ℕ} (a : Alloc) (r : (i : Agent) → Fin (d i) → Row K) : Prop :=
  ∀ i j, i ≠ j →
    (∀ z, val (r i z) (bundle a j) ≤ val (r i z) (bundle a i)) ∨
    (∃ g ∈ bundle a j, ∀ z, val (r i z) ((bundle a j).erase g) ≤ val (r i z) (bundle a i))

def covered {d : Agent → ℕ} (U : Region K) (r : (i : Agent) → Fin (d i) → Row K)
    (cuts : Cuts) : Prop :=
  ∀ v, U v → (∀ i g, 0 ≤ v i g) ∧
    (∀ i S T, cuts i S T → val (v i) S < val (v i) T) ∧
    ∃ c : (i : Agent) → Fin (d i) → K, (∀ i z, 0 ≤ c i z) ∧
       (∀ i g, v i g = ∑ z, c i z * r i z g)

def goodLeaf {d : Agent → ℕ} (U : Region K) (r : (i : Agent) → Fin (d i) → Row K)
    (cuts : Cuts) (m : Alloc → ℕ) : Prop :=
  covered U r cuts ∧ (0 : K) < ∑ a, (m a : K) ∧
    (∀ i j, i ≠ j → ∀ z,
      expected (fun a => (m a : K)) (r i z) j ≤ expected (fun a => (m a : K)) (r i z) i) ∧
    (∀ a, (0 : K) < (m a : K) → directEF1 a r ∧ directPO a r cuts)

def lottery (m : Alloc → ℕ) : Alloc → K := fun a => (∑ b, (m b : K))⁻¹ * (m a : K)

section SingleRow

variable {d : ℕ} {u : Row K} {r : Fin d → Row K} {c : Fin d → K}

omit [LinearOrder K] [IsStrictOrderedRing K] in
private theorem val_expand (hc : ∀ g, u g = ∑ z, c z * r z g) (S : Finset Good) :
    val u S = ∑ z, c z * val (r z) S := by
  unfold val
  simp only [hc, mul_sum]
  rw [sum_comm]

private theorem ray_le (h : ∀ g, u g = ∑ z, c z * r z g)
    (hc : ∀ z, 0 ≤ c z) {A B : Finset Good}
    (hb : ∀ z, val (r z) B ≤ val (r z) A) : val u B ≤ val u A := by
  rw [val_expand h B, val_expand h A]
  exact sum_le_sum (fun z _ => mul_le_mul_of_nonneg_left (hb z) (hc z))

private theorem strictLoss (h : ∀ g, u g = ∑ z, c z * r z g)
    (hc : ∀ z, 0 ≤ c z) {A B S T : Finset Good} (hs : val u S < val u T)
    (hb : ∀ z, val (r z) B ≤ val (r z) A)
    (ht : ∀ z, val (r z) A ≤ val (r z) B → val (r z) T ≤ val (r z) S) :
    val u B < val u A := by
  by_contra bad
  apply not_le_of_gt hs
  rw [val_expand h T, val_expand h S]
  apply sum_le_sum
  intro z _
  rcases eq_or_lt_of_le (hc z) with hz | hz
  · rw [← hz, zero_mul, zero_mul]
  apply mul_le_mul_of_nonneg_left _ hz.le
  apply ht
  by_contra hno
  apply bad
  rw [val_expand h B, val_expand h A]
  exact sum_lt_sum (fun k _ => mul_le_mul_of_nonneg_left (hb k) (hc k))
      ⟨z, mem_univ z, mul_lt_mul_of_pos_left (lt_of_not_ge hno) hz⟩

end SingleRow

theorem directLeaf {d : Agent → ℕ} {U : Region K} {r : (i : Agent) → Fin (d i) → Row K}
    {cuts : Cuts} {m : Alloc → ℕ} (check : goodLeaf U r cuts m) {v : Agent → Row K}
    (hv : U v) : fairLottery (lottery m) v := by
  obtain ⟨cov, total, ex, support⟩ := check
  obtain ⟨nn, strict, c, hc, gen⟩ := cov v hv
  apply leaf v nn (fun i u => u = v i) (fun i => ⟨v i, rfl, fun _ _ => Iff.rfl⟩)
    r c hc gen (fun a => (m a : K)) (fun a => Nat.cast_nonneg _) total ex
  · intro a ha i j hij u hu
    change u = v i at hu
    subst u
    rcases (support a ha).1 i j hij with h | ⟨g, hg, h⟩
    · exact Or.inl (ray_le (gen i) (hc i) h)
    · exact Or.inr ⟨g, hg, ray_le (gen i) (hc i) h⟩
  · intro a ha b
    rcases (support a ha).2 b with h | ⟨i, S, T, hcut, h, htest⟩
    · right
      intro i u hu
      change u = v i at hu
      subst u
      exact ray_le (gen i) (hc i) (h i)
    · left
      refine ⟨i, ?_⟩
      intro u hu
      change u = v i at hu
      subst u
      exact strictLoss (gen i) (hc i) (strict i S T hcut) h htest

inductive tree : Region K → Prop where
  | terminal {d : Agent → ℕ} {U : Region K} {r : (i : Agent) → Fin (d i) → Row K}
      {cuts : Cuts} {m : Alloc → ℕ} (check : goodLeaf U r cuts m) : tree U
  | split {U : Region K} (i : Agent) (S T : Finset Good)
      (left : tree (fun v => U v ∧ val (v i) S ≤ val (v i) T))
      (right : tree (fun v => U v ∧ val (v i) T < val (v i) S)) : tree U

private theorem descend {U : Region K} (cert : tree U) (v : Agent → Row K) (hv : U v) :
    ∃ m : Alloc → ℕ, ∀ w, U w → (∀ i, sameOrder (v i) (w i)) → fairLottery (lottery m) w := by
  induction cert with
  | @terminal _ _ _ _ m check =>
    exact ⟨m, fun _ hw _ => directLeaf check hw⟩
  | split i S T _ _ ihL ihR =>
    rcases le_or_gt (val (v i) S) (val (v i) T) with h | h
    · obtain ⟨m, ok⟩ := ihL ⟨hv, h⟩
      exact ⟨m, fun w hw ho => ok w ⟨hw, (ho i S T).mp h⟩ ho⟩
    · obtain ⟨m, ok⟩ := ihR ⟨hv, h⟩
      exact ⟨m, fun w hw ho => ok w
        ⟨hw, lt_of_not_ge (fun h' => (not_le_of_gt h) ((ho i S T).mpr h'))⟩ ho⟩

theorem forest (roots : Region K → Prop)
    (cert : ∀ U, roots U → tree U)
    (cover : ∀ v : Agent → Row K, (∀ i g, 0 ≤ v i g) →
      ∃ U, roots U ∧ U v ∧ (∀ w, (∀ i, sameOrder (v i) (w i)) → U w))
    (v : Agent → Row K) (hv : ∀ i g, 0 ≤ v i g) :
    ∃ m : Alloc → ℕ, ∀ w, (∀ i, sameOrder (v i) (w i)) → fairLottery (lottery m) w := by
  obtain ⟨U, present, hvU, hwU⟩ := cover v hv
  obtain ⟨m, works⟩ := descend (cert U present) v hvU
  exact ⟨m, fun w ho => works w (hwU w ho) ho⟩

#print directPO
#print directEF1
#print covered
#print goodLeaf
#print lottery
#print tree
#check @directLeaf
#print axioms directLeaf
#check @forest
#print axioms forest

end FiveGoods

namespace FiveGoods
open Finset
variable {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]

abbrev Ranking := Agent → Equiv.Perm Good

def switch (p : Ranking) (i : Agent) (x y : Good) : Ranking := fun j =>
  if j = i then (Equiv.swap x y).trans (p i) else p j

def sortedAt (v : Agent → Row K) (p : Ranking) : Prop :=
  ∀ i, Monotone (v i ∘ p i)

def root (score : Ranking → ℕ) (p : Ranking) : Region K := fun v =>
  (∀ i g, 0 ≤ v i g) ∧ sortedAt v p ∧
    ∀ i (x y : Good), x.val + 1 = y.val → score p < score (switch p i x y) →
      v i (p i x) < v i (p i y)

omit [Field K] [IsStrictOrderedRing K] in
private theorem swap_preserves {p : Ranking} {v : Agent → Row K} {i : Agent} {x y : Good}
    (ordered : sortedAt v p) (tie : v i (p i x) = v i (p i y)) :
    sortedAt v (switch p i x y) := by
  intro j
  have eq : v j ∘ switch p i x y j = v j ∘ p j := by
    funext z
    by_cases hj : j = i
    · subst j
      by_cases hx : z = x
      · subst z
        simpa [switch] using tie.symm
      by_cases hy : z = y
      · subst z
        simpa [switch] using tie
      simp [switch, Equiv.swap_apply_of_ne_of_ne hx hy]
    · simp [switch, hj]
  rw [eq]
  exact ordered j

private theorem maximize {α : Type*} [Fintype α] (P : α → Prop) (s : α → ℕ)
    (x : α) (hx : P x) : ∃ y, P y ∧ ∀ z, P z → s z ≤ s y := by
  classical
  let values := univ.filter P
  have h : values.Nonempty := ⟨x, mem_filter.mpr ⟨mem_univ _, hx⟩⟩
  obtain ⟨y, hy, best⟩ := exists_max_image values s h
  exact ⟨y, (mem_filter.mp hy).2, fun z hz => best z (mem_filter.mpr ⟨mem_univ _, hz⟩)⟩

omit [IsStrictOrderedRing K] in
private theorem bestRoot (score : Ranking → ℕ) (v : Agent → Row K)
    (nonneg : ∀ i g, 0 ≤ v i g) : ∃ p, root score p v := by
  obtain ⟨p, sorted, best⟩ := maximize (sortedAt v) score (fun i => Tuple.sort (v i))
    (fun i => Tuple.monotone_sort (v i))
  refine ⟨p, nonneg, sorted, ?_⟩
  intro i x y adj better
  have xy : x ≤ y := Fin.le_def.mpr (le_trans (Nat.le_succ _) (le_of_eq adj))
  apply lt_of_le_of_ne (sorted i xy)
  intro heq
  exact (not_le_of_gt better) (best _ (swap_preserves (x := x) (y := y) (i := i) sorted heq))

omit [IsStrictOrderedRing K] in
private theorem same_root {score : Ranking → ℕ} {v w : Agent → Row K} {p : Ranking}
    (hv : root score p v) (same : ∀ i, sameOrder (v i) (w i)) : root score p w := by
  have item (i : Agent) (x y : Good) : v i x ≤ v i y ↔ w i x ≤ w i y := by
    simpa [val] using same i {x} {y}
  refine ⟨?_, ?_, ?_⟩
  · intro i g
    have h : val (v i) ∅ ≤ val (v i) {g} := by simpa [val] using hv.1 i g
    simpa [val] using (same i ∅ {g}).mp h
  · intro i x y le
    exact (item i (p i x) (p i y)).mp (hv.2.1 i le)
  · intro i x y adj better
    exact lt_of_not_ge (fun h => (not_le_of_gt (hv.2.2 i x y adj better))
        ((item i (p i y) (p i x)).mpr h))

theorem rankingForest (score : Ranking → ℕ)
    (trees : ∀ p, tree (K := K) (root score p))
    (v : Agent → Row K) (nonneg : ∀ i g, 0 ≤ v i g) :
    ∃ m : Alloc → ℕ, ∀ w, (∀ i, sameOrder (v i) (w i)) → fairLottery (lottery m) w := by
  obtain ⟨p, hp⟩ := bestRoot score v nonneg
  obtain ⟨m, works⟩ := descend (trees p) v hp
  exact ⟨m, fun w ho => works w (same_root hp ho) ho⟩

#print Ranking
#print switch
#print sortedAt
#print root
#check @rankingForest
#print axioms rankingForest
end FiveGoods

namespace FiveGoods
open Finset
variable {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]
variable (σ : Equiv.Perm Agent) (τ : Equiv.Perm Good)

def permRank (p : Ranking) : Ranking := fun i => (p (σ i)).trans τ.symm

def permProfile (v : Agent → Row K) : Agent → Row K := fun i g => v (σ i) (τ g)

def permAlloc : Equiv.Perm Alloc where
  toFun a := fun g => σ.symm (a (τ g))
  invFun a := fun g => σ (a (τ.symm g))
  left_inv a := by funext g; simp
  right_inv a := by funext g; simp

private theorem transport_bundle (a : Alloc) (i : Agent) :
    (bundle (permAlloc σ τ a) i).map τ.toEmbedding = bundle a (σ i) := by
  ext g
  simp only [mem_map, bundle, mem_filter, mem_univ, true_and, Equiv.toEmbedding_apply]
  constructor
  · rintro ⟨h, hh, rfl⟩
    exact σ.symm_apply_eq.mp hh
  · intro h
    refine ⟨τ.symm g, ?_, τ.apply_symm_apply g⟩
    change σ.symm (a (τ (τ.symm g))) = i
    rw [τ.apply_symm_apply, σ.symm_apply_eq]
    exact h

omit [LinearOrder K] [IsStrictOrderedRing K] in
private theorem transport_val (v : Agent → Row K) (i : Agent) (S : Finset Good) :
    val (permProfile σ τ v i) S = val (v (σ i)) (S.map τ.toEmbedding) := by
  unfold val
  rw [sum_map]
  rfl

omit [LinearOrder K] [IsStrictOrderedRing K] in
private theorem transport_utility (v : Agent → Row K) (a : Alloc) (i j : Agent) :
    val (permProfile σ τ v i) (bundle (permAlloc σ τ a) j) =
      val (v (σ i)) (bundle a (σ j)) := by
  rw [transport_val, transport_bundle]

omit [LinearOrder K] [IsStrictOrderedRing K] in
private theorem transport_expected (v : Agent → Row K) (m : Alloc → K) (i j : Agent) :
    expected m (permProfile σ τ v i) j =
      expected (m ∘ permAlloc σ τ) (v (σ i)) (σ j) := by
  unfold expected
  rw [← Equiv.sum_comp (permAlloc σ τ) (fun a => m a * val (permProfile σ τ v i) (bundle a j))]
  apply sum_congr rfl
  intro a _
  rw [transport_utility]
  rfl

omit [IsStrictOrderedRing K] in
private theorem transport_fair {v : Agent → Row K} {m : Alloc → K}
    (fair : fairLottery m (permProfile σ τ v)) :
    fairLottery (m ∘ permAlloc σ τ) v := by
  obtain ⟨nn, total, ex, support⟩ := fair
  refine ⟨fun a => nn _, Equiv.sum_comp (permAlloc σ τ) m |>.trans total, ?_, ?_⟩
  · intro i j hij
    obtain ⟨i, rfl⟩ := σ.surjective i
    obtain ⟨j, rfl⟩ := σ.surjective j
    rw [← transport_expected, ← transport_expected]
    exact ex i j (fun h => hij (congrArg σ h))
  · intro a ha
    obtain ⟨ef, po⟩ := support (permAlloc σ τ a) ha
    constructor
    · intro i j hij
      obtain ⟨i, rfl⟩ := σ.surjective i
      obtain ⟨j, rfl⟩ := σ.surjective j
      rcases ef i j (fun h => hij (congrArg σ h)) with h | ⟨g, hg, h⟩
      · rw [transport_utility, transport_utility] at h
        exact Or.inl h
      · rw [transport_utility, transport_val, map_erase, transport_bundle] at h
        refine Or.inr ⟨τ g, ?_, h⟩
        rw [← transport_bundle σ τ]
        exact mem_map.mpr ⟨g, hg, rfl⟩
    · rintro ⟨b, weak, i, strict⟩
      obtain ⟨i, rfl⟩ := σ.surjective i
      apply po
      refine ⟨permAlloc σ τ b, ?_, i, ?_⟩
      · intro j
        rw [transport_utility, transport_utility]
        exact weak _
      · rw [transport_utility, transport_utility]
        exact strict

omit [IsStrictOrderedRing K] in
private theorem transport_root {score : Ranking → ℕ} {v : Agent → Row K} {p : Ranking}
    (invariant : ∀ q, score (permRank σ τ q) = score q)
    (h : root score p v) : root score (permRank σ τ p) (permProfile σ τ v) := by
  have step (i : Agent) (x : Good) :
      permProfile σ τ v i (permRank σ τ p i x) = v (σ i) (p (σ i) x) := by
    simp [permProfile, permRank]
  refine ⟨fun i g => h.1 _ _, ?_, ?_⟩
  · intro i x y hxy
    simp only [Function.comp_apply, step]
    exact h.2.1 _ hxy
  · intro i x y adj better
    have comm : switch (permRank σ τ p) i x y = permRank σ τ (switch p (σ i) x y) := by
      funext j
      apply Equiv.ext
      intro g
      by_cases hj : j = i
      · subst j
        simp [permRank, switch]
      · simp [permRank, switch, hj]
    rw [comm, invariant, invariant] at better
    rw [step, step]
    exact h.2.2 _ x y adj better

theorem orbitForest (score : Ranking → ℕ)
    (invariant : ∀ σ τ p, score (permRank σ τ p) = score p)
    (trees : ∀ p, ∃ σ τ, tree (K := K) (root score (permRank σ τ p)))
    (v : Agent → Row K) (nonneg : ∀ i g, 0 ≤ v i g) :
    ∃ m : Alloc → ℕ, ∀ w, (∀ i, sameOrder (v i) (w i)) → fairLottery (lottery m) w := by
  obtain ⟨p, hp⟩ := bestRoot score v nonneg
  obtain ⟨σ, τ, cert⟩ := trees p
  have base := transport_root σ τ (invariant σ τ) hp
  obtain ⟨m, works⟩ := descend cert (permProfile σ τ v) base
  refine ⟨m ∘ permAlloc σ τ, ?_⟩
  intro w same
  have renamed (i : Agent) : sameOrder (permProfile σ τ v i) (permProfile σ τ w i) := by
    intro A B
    rw [transport_val, transport_val, transport_val, transport_val]
    exact same _ _ _
  have ok := works _ (same_root base renamed) renamed
  have lottery_eq : lottery (K := K) (m ∘ permAlloc σ τ) = lottery m ∘ permAlloc σ τ := by
    funext a
    unfold lottery
    simp only [Function.comp_apply]
    rw [Equiv.sum_comp (permAlloc σ τ) (fun b => (m b : K))]
  rw [lottery_eq]
  exact transport_fair σ τ ok

#print permRank
#check @orbitForest
#print axioms orbitForest

end FiveGoods
