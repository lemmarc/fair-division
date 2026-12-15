import Leaf

namespace StatementCheck

open Finset
abbrev N := Fin 3
abbrev G := Fin 5
abbrev A := G → N
abbrev R := N → Equiv.Perm G
variable {F : Type*} [Field F] [LinearOrder F] [IsStrictOrderedRing F]

def contents (a : A) (i : N) : Finset G := univ.filter (fun g => a g = i)

def value (u : G → F) (S : Finset G) := ∑ g ∈ S, u g

def law (w : A → ℕ) (a : A) : F := (∑ b, (w b : F))⁻¹ * (w a : F)

def reindex (s : Equiv.Perm N) (t : Equiv.Perm G) (p : R) : R :=
    fun i => (p (s i)).trans t.symm

def exchange (p : R) (i : N) (k l : G) : R :=
    fun j => if j = i then (Equiv.swap k l).trans (p i) else p j

def start (score : R → ℕ) (p : R) (v : N → G → F) : Prop :=
    (∀ i g, 0 ≤ v i g) ∧
    (∀ i, Monotone (fun k => v i (p i k))) ∧
    ∀ i (k l : G), k.val + 1 = l.val → score p < score (exchange p i k l) →
      v i (p i k) < v i (p i l)

def acceptable (u : N → G → F) (p : A → F) : Prop :=
    (∀ a, 0 ≤ p a) ∧ (∑ a, p a) = 1 ∧
    (∀ i j, i ≠ j →
      (∑ a, p a * value (u i) (contents a j)) ≤ ∑ a, p a * value (u i) (contents a i)) ∧
    ∀ a, 0 < p a →
      (∀ i j, i ≠ j →
        value (u i) (contents a j) ≤ value (u i) (contents a i) ∨
        ∃ g ∈ contents a j, value (u i) ((contents a j).erase g) ≤ value (u i) (contents a i)) ∧
      ¬∃ b : A, (∀ i, value (u i) (contents a i) ≤ value (u i) (contents b i)) ∧
        ∃ i, value (u i) (contents a i) < value (u i) (contents b i)

theorem conditional
    (score : R → ℕ)
    (invariance : ∀ s t p, score (reindex s t p) = score p)
    (certs : ∀ p, ∃ s t, FiveGoods.tree (K := F) (start score (reindex s t p)))
    (v : N → G → F) (nonneg : ∀ i g, 0 ≤ v i g) :
    ∃ w : A → ℕ, ∀ u : N → G → F,
      (∀ i S T, value (v i) S ≤ value (v i) T ↔ value (u i) S ≤ value (u i) T) →
      acceptable u (law w) :=
  FiveGoods.orbitForest score invariance certs v nonneg

#print acceptable
#check @conditional
#print axioms conditional
end StatementCheck
