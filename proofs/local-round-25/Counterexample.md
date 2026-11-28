# Nonreal roots for the Ehrhart numerator of a matroid independence polytope

**Theorem.** Let $M$ be the rank-two matroid on three parallel classes of sizes $3,561,600$. The Ehrhart $h^*$-polynomial of the independence polytope $I(M)$ has a nonreal zero.

This disproves the independence-polytope assertion in Luis Ferroni's Conjecture 5.1.2. The basis-polytope assertion in the same conjecture was already disproved by Houshan Fu. Fu's rank-two example has classes of sizes $4,561,600$ and uses the basis polytope. In fact, the basis polytope of the particular matroid in our theorem has a real-rooted numerator by Fu's Theorem 1.1(1). [Ferroni, Conjecture 5.1.2, printed page 80](https://amsdottorato.unibo.it/id/eprint/9945/1/FerroniRivetti_Luis_tesi.pdf#page=94) · [Fu, Theorem 1.1](https://arxiv.org/html/2609.37439v2#S1)

## The polytope and a useful relation

The independent sets of $M$ are the empty set, the singletons and the pairs meeting two distinct classes. Write $x(C)=\sum_{i\in C}x_i$. The convex hull of their indicator vectors is given by $x_i\ge0$, $x(C)\le1$ for each class and $\sum x_i\le2$. This is the rank-inequality characterization of matroid independence polytopes. Alternatively, the constraint matrix is totally unimodular: after negating its bottom (total-sum) row, every column of the unsigned class and total-sum rows has one $+1$ and one $-1$, and adjoining signed identity rows preserves total unimodularity. Its vertices are integral and are precisely among the displayed indicator vectors. Since it contains zero and all unit vectors, the dimension is $n=1164$. [Ferroni, Theorem 1.2.15](https://amsdottorato.unibo.it/id/eprint/9945/1/FerroniRivetti_Luis_tesi.pdf#page=34)

For any loopless rank-two matroid with $n$ elements, add an extra parallel class consisting of one new element, obtaining $M^+$. In the half of $I(M)$ with $1\le\sum x_i\le2$, the new coordinate $y=2-\sum x_i$ lies between zero and one. The map $x\mapsto(x,y)$ identifies this part, including its affine integer lattice, with the basis polytope $B(M^+)$. The part where $\sum x_i\le1$ is the standard unimodular $n$-simplex. Their common facet is the standard unimodular $(n-1)$-simplex. Additivity of the Ehrhart series and a common denominator $(1-t)^{n+1}$ therefore yield

$$
h^*_{I(M)}(t)=h^*_{B(M^+)}(t)+1-(1-t)=h^*_{B(M^+)}(t)+t.
$$

For a parallel class of size $s$ in a rank-two basis matroid on $m$ elements, write

$$
p_{s,m}(t)=\sum_{j\ge1}\sum_{i=j}^{s}\binom{i}{j}\binom{m-i-1}{j-1}t^j.
$$

The rank-two formula of Ferroni, Jochemko and Schröter gives the basis numerator as $\sum_j\binom{m}{2j}t^j-\sum_s p_{s,m}(t)$, summing over the classes with multiplicity. In our example $m=1165$ after the singleton extension, and $p_{1,m}=t$, so the new singleton's term cancels. Comparing with Fu's $(4,561,600)$ basis example shows that the two numerators differ by $p_{4,m}-p_{3,m}$, which has degree at most four. This explains the choice of parameters. [Ferroni, Jochemko and Schröter, Proposition 5.1](https://arxiv.org/abs/2106.08183) · [Fu, equations (2.1), (4.2) and (4.3)](https://arxiv.org/html/2609.37439v2#S4)

## Exact witness

Use the convention $\binom{x}{y}=0$ when $y<0$ or $y>x$. The preceding identities give $H(t)=h^*_{I(M)}(t)=\sum_{j=0}^{564}h_jt^j$, where

$$
h_j=\binom{564}{j}\binom{601}{j}
   +\binom{563}{j}\binom{601}{j-1}
   +\binom{562}{j}\binom{602}{j-1}
   -\sum_{i=j}^3\binom{i}{j}\binom{1164-i}{j-1}.
$$

In particular $h_0=1$ and $h_{564}=\binom{601}{564}$. Evaluating by Horner's rule at the integer $t=-661$ gives

$$
H'(-661)^2-H(-661)H''(-661)<0.
$$

This is an exact integer comparison. Start with $(v,f,s)=(0,0,0)$ and, for $j$ decreasing from $564$ through zero, replace it simultaneously by $(h_j-661v,\ v-661f,\ 2f-661s)$. The final entries give the value and the first two derivatives. A short way to report their relative sizes is $v>0$, $2|f|<3v$ and $s>3v$, so that $f^2<9v^2/4<vs$. More precisely, $-223v^2<100(f^2-vs)<-222v^2$. The two programs evaluate the same expression on coefficients obtained by different methods. The closed-form program also checks Fu's transformed test point $481$. [Closed form](independence.py) · [Direct lattice count](verify_counts.py) · [Kernel proof of nonreal roots](Counterexample.lean)

If a nonzero real polynomial $H$ has only real zeros $r_i$, then at every $x$ outside its zero set,

$$
H'(x)^2-H(x)H''(x)=H(x)^2\sum_i(x-r_i)^{-2}\ge0.
$$

At a zero the expression is $H'(x)^2\ge0$. Hence the strict inequality contradicts real-rootedness and proves the theorem.

## Independent verification from lattice points

There is an elementary way to see why the constraints give exactly the integer points of $kI(M)$. When $k>0$, write down $x_i$ copies of edge $i$, keeping each parallel class in a single consecutive block. Distribute the resulting list cyclically among $k$ boxes. Each class has length at most $k$, so no box contains two edges of that class. The list has length at most $2k$, so each box contains at most two edges. Each box therefore gives a forest, and the sum of their incidence vectors is $x$. The converse follows from the defining linear inequalities, and $k=0$ has only the origin. The Lean proof gives an equivalent inductive construction for arbitrary class sizes. [Integer decomposition and convex hull](IDP.lean)

For $k\ge0$, the number of lattice points in $kI(M)$ is

$$
\binom{n+2k}{n}-
\sum_{c\in\{3,561,600\}}\sum_{j=k+1}^{2k}
\binom{j+c-1}{c-1}\binom{2k-j+n-c}{n-c}.
$$

The first term counts all nonnegative integer vectors with sum at most $2k$. In any such vector at most one parallel class can have sum above $k$. If that class has size $c$ and sum $j$, the product counts the assignments inside and outside it by stars and bars. For each $k=0,\ldots,1164$ the program computes the count, multiplies the series by $(1-t)^{1165}$ through degree 1164, and compares every resulting coefficient with the closed form. The numerator of an integral polytope of dimension 1164 has degree at most 1164, so these values determine it. The Lean development constructs the class-sum bijections, proves uniqueness for bounded numerators, and checks the convolution for all 1,165 dilations of the actual convex hull. See the README for the scope of the kernel and compiled checks. [Independent replay](verify_counts.py) · [Integer vectors](Counting.lean) · [Convex hull numerator](HullCounterexample.lean)

For an independent finite proof from only the nineteen highest coefficients, see the argument using interior lattice points and Newton sums. [Short certificate](Interior.md)

## An infinite extension

Take three classes $(3,a,a+29)$, with $a$ tending to infinity. With $d=a+3$ and $m=2a+33$, our numerator differs from Fu's basis example $(4,a,a+29)$ by $D(t)=p_{4,m}-p_{3,m}$, whose coefficient of $t^j$ is $\binom4j\binom{m-5}{j-1}$ for $1\le j\le4$. These coefficients are $O(d^3)$. Both polynomials have the same degree $d$ and leading coefficient $\ell=\binom{d+27}{d}\ge1$. In the normalized reversed polynomial $\ell^{-1}\sum_j h_j(-x/d^2)^{d-j}$ the difference between the two expressions and their first two derivatives tends uniformly to zero on bounded intervals. Indeed, for $|x|\le R$ with $R\ge1$, the four terms after up to two derivatives are bounded in total by $O(d^5(R/d^2)^{d-6})$ once $d^2>R$. Fu's limiting Laguerre expression is strictly negative at a fixed real point, so the same is true for the independence numerators when $a$ is sufficiently large. This proves infinitely many counterexamples, without identifying the first $a$ for the fixed gap $29$. [Fu, Lemma 4.2 and Theorem 1.1(3)](https://arxiv.org/html/2609.37439v2#S4)
