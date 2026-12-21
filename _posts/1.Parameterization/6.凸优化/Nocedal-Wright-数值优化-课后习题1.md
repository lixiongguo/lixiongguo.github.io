
本文从 *Numerical Optimization* (Jorge Nocedal, Stephen J. Wright, 2nd ed., Springer, 2006) 的 PDF 中抽取第 2–19 章的全部章末习题，共 **236 题**，保留英文原文与公式。原书第 14 章在 14.15 之后直接编号为 14.17（书中没有 14.16），故此处编号与原书一致，并非遗漏。

各章题量：2 章 16 题，3 章 15 题，4 章 12 题，5 章 12 题，6 章 12 题，7 章 8 题，8 章 13 题，9 章 13 题，10 章 6 题，11 章 10 题，12 章 22 题，13 章 11 题，14 章 16 题，15 章 8 题，16 章 27 题，17 章 12 题，18 章 9 题，19 章 14 题。第 1 章（Introduction）没有章末习题。

## 第 2 章　Fundamentals of Unconstrained Optimization

### 2.1

Compute the gradient $\nabla f (x)$ and Hessian $\nabla^{2} f (x)$ of the Rosenbrock function

$$
f (x) = 100(x_{2} - x_{1}^{2})^{2} + (1 - x_{1})^{2}. \tag{2.22}
$$

Show that $x^{*} = (1, 1)^{T}$ is the only local minimizer of this function, and that the Hessian matrix at that point is positive definite.

### 2.2

Show that the function $f (x) = 8x_{1} + 12x_{2} + x_{1}^{2} - 2x_{2}^{2}$ has only one stationary point, and that it is neither a maximum or minimum, but a saddle point. Sketch the contour lines of $f$.

### 2.3

Let $a$ be a given $n$-vector, and $A$ be a given $n \times n$ symmetric matrix. Compute the gradient and Hessian of $f_{1}(x) = a^{T} x$ and $f_{2}(x) = x^{T} Ax$.

### 2.4

Write the second-order Taylor expansion (2.6) for the function $\cos (1/x)$ around a nonzero point $x$, and the third-order Taylor expansion of $\cos (x)$ around any point $x$. Evaluate the second expansion for the specific case of $x = 1.$

### 2.5

Consider the function $f:\mathbb{R}^2\to\mathbb{R}$ defined by $f(x)=\|x\|^2$. Show that the sequence of iterates $\{x_k\}$ defined by

$$
x_k=\left(1+\frac{1}{2^k}\right)\begin{bmatrix}\cos k\\ \sin k\end{bmatrix}
$$

satisfies $f(x_{k+1})<f(x_k)$ for $k=0,1,2,\ldots$. Show that every point on the unit circle $\{x \mid \|x\|^2=1\}$ is a limit point for $\{x_k\}$. Hint: Every value $\theta\in[0,2\pi]$ is a limit point of the subsequence $\{\xi_k\}$ defined by

$$
\xi_k=k(\operatorname{mod} 2\pi)=k-2\pi\left\lfloor\frac{k}{2\pi}\right\rfloor,
$$

where the operator $\lfloor\cdot\rfloor$ denotes rounding down to the next integer.

### 2.6

Prove that all isolated local minimizers are strict. (Hint: Take an isolated local minimizer $x^{*}$ and a neighborhood $\mathcal{N}$. Show that for any $x \in \mathcal{N}, x\ne x^{*}$ we must have $f (x) > f (x^{*}).)$

### 2.7

Suppose that $f (x) = x^{T} Qx$, where $Q$ is an $n \times n$ symmetric positive semidefinite matrix. Show using the definition (1.4) that $f (x)$ is convex on the domain $\mathbb{R}^{n}$. Hint: It may be convenient to prove the following equivalent inequality:

$$
f (y + \alpha(x - y)) - \alpha f (x) - (1 - \alpha) f (y) \le 0,
$$

for all $\alpha \in [0, 1]$ and all $x, y \in \mathbb{R}^{n}$.

### 2.8

Suppose that $f$ is a convex function. Show that the set of global minimizers of $f$ is a convex set.

### 2.9

Consider the function $f(x_1,x_2)=(x_1+x_2^2)^2$. At the point $x^T=(1,0)$ we consider the search direction $p^T=(-1,1)^T$. Show that $p$ is a descent direction and find all minimizers of the problem (2.10).

### 2.10

Suppose that $\tilde f(z)=f(x)$, where $x=Sz+s$ for some $S\in\mathbb{R}^{n\times n}$ and $s\in\mathbb{R}^n$. Show that

$$
\nabla\tilde f(z)=S^T\nabla f(x),\qquad \nabla^2\tilde f(z)=S^T\nabla^2 f(x)S.
$$

(Hint: Use the chain rule to express $d\tilde f/dz_j$ in terms of $df/dx_i$ and $dx_i/dz_j$ for all $i,j=1,2,\ldots,n$.)

### 2.11

Show that the symmetric rank-one update (2.18) and the BFGS update (2.19) are scale-invariant if the initial Hessian approximations $B_{0}$ are chosen appropriately. That is, using the notation of the previous exercise, show that if these methods are applied to $f (x)$ starting from $x_{0} = Sz_{0} + s$ with initial Hessian $B_{0}$, and to $\tilde{f} (z)$ starting from $z_{0}$ with initial Hessian $S^{T} B_{0}S$, then all iterates are related by $x_{k} = Sz_{k} + s$. (Assume for simplicity that the methods take unit step lengths.)

### 2.12

Suppose that a function $f$ of two variables is poorly scaled at the solution $x^{*}$. Write two Taylor expansions of $f$ around $x^{*}$—one along each coordinate direction—and use them to show that the Hessian $\nabla^{2} f (x^{*})$ is ill-conditioned.

### 2.13

(For this and the following three questions, refer to the material on "Rates of Convergence" in Section A.2 of the Appendix.) Show that the sequence $x_{k} = 1/k$ is not Q-linearly convergent, though it does converge to zero. (This is called *sublinear* convergence.)

### 2.14

Show that the sequence $x_{k} = 1 + (0.5)^{2^{k}}$ is Q-quadratically convergent to 1.

### 2.15

Does the sequence $x_{k} = 1/k!$ converge Q-superlinearly? Q-quadratically?

### 2.16

Consider the sequence $\{x_k\}$ defined by

$$
x_k=\begin{cases}
\left(\dfrac{1}{4}\right)^{2^k}, & k\ \text{even},\\[6pt]
(x_{k-1})/k, & k\ \text{odd}.
\end{cases}
$$

Is this sequence Q-superlinearly convergent? Q-quadratically convergent? R-quadratically convergent?

## 第 3 章　Line Search Methods

### 3.1

Program the steepest descent and Newton algorithms using the backtracking line search, Algorithm 3.1. Use them to minimize the Rosenbrock function (2.22). Set the initial step length $\alpha_{0} = 1$ and print the step length used by each method at each iteration. First try the initial point $x_{0} = (1.2, 1.2)^{T}$ and then the more difficult starting point $x_{0} = (-1.2, 1)^{T}$.

### 3.2

Show that if $0 < c_{2} < c_{1} < 1$, there may be no step lengths that satisfy the Wolfe conditions.

### 3.3

Show that the one-dimensional minimizer of a strongly convex quadratic function is given by (3.55).

### 3.4

Show that the one-dimensional minimizer of a strongly convex quadratic function always satisfies the Goldstein conditions (3.11).

### 3.5

Prove that $\|Bx\| \ge \|x\|/\|B^{-1}\|$ for any nonsingular matrix $B$. Use this fact to establish (3.19).

### 3.6

Consider the steepest descent method with exact line searches applied to the convex quadratic function (3.24). Using the properties given in this chapter, show that if the initial point is such that $x_{0} - x^{*}$ is parallel to an eigenvector of $Q$, then the steepest descent method will find the solution in one step.

### 3.7

Prove the result (3.28) by working through the following steps. First, use (3.26) to show that

$$
\|x_k-x^*\|_Q^2-\|x_{k+1}-x^*\|_Q^2
=2\alpha_k\nabla f_k^T Q(x_k-x^*)-\alpha_k^2\nabla f_k^T Q\nabla f_k,
$$

where $\|\cdot\|_Q$ is defined by (3.27). Second, use the fact that $\nabla f_k=Q(x_k-x^*)$ to obtain

$$
\|x_k-x^*\|_Q^2-\|x_{k+1}-x^*\|_Q^2
=\frac{2(\nabla f_k^T\nabla f_k)^2}{\nabla f_k^T Q\nabla f_k}
-\frac{(\nabla f_k^T\nabla f_k)^2}{(\nabla f_k^T Q\nabla f_k)}
$$

and

$$
\|x_k-x^*\|_Q^2=\nabla f_k^T Q^{-1}\nabla f_k.
$$

### 3.8

Let $Q$ be a positive definite symmetric matrix. Prove that for any vector $x$, we have

$$
\frac{(x^T x)^2}{(x^T Qx)(x^T Q^{-1}x)}\ge \frac{4\lambda_n\lambda_1}{(\lambda_n+\lambda_1)^2},
$$

where $\lambda_n$ and $\lambda_1$ are, respectively, the largest and smallest eigenvalues of $Q$. (This relation, which is known as the Kantorovich inequality, can be used to deduce (3.29) from (3.28).)

### 3.9

Program the BFGS algorithm using the line search algorithm described in this chapter that implements the strong Wolfe conditions. Have the code verify that $y_{k}^{T} s_{k}$ is always positive. Use it to minimize the Rosenbrock function using the starting points given in Exercise 3.1.

### 3.10

Compute the eigenvalues of the 2 diagonal blocks of (3.52) and verify that each block has a positive and a negative eigenvalue. Then compute the eigenvalues of $A$ and verify that its inertia is the same as that of $B$.

### 3.11

Describe the effect that the modified Cholesky factorization (3.50) would have on the Hessian $\nabla^{2} f (x_{k}) = \operatorname{diag} (-2, 12, 4)$.

### 3.12

Consider a block diagonal matrix $B$ with $1 \times 1$ and $2 \times 2$ blocks. Show that the eigenvalues and eigenvectors of $B$ can be obtained by computing the spectral decomposition of each diagonal block separately.

### 3.13

Show that the quadratic function that interpolates $\phi(0)$, $\phi'(0)$, and $\phi(\alpha_0)$ is given by (3.57). Then, make use of the fact that the sufficient decrease condition (3.6a) is not satisfied at $\alpha_0$ to show that this quadratic has positive curvature and that the minimizer satisfies

$$
\alpha_1<\frac{\alpha_0}{2(1-c_1)}.
$$

Since $c_1$ is chosen to be quite small in practice, this inequality indicates that $\alpha_1$ cannot be much greater than $\frac{1}{2}$ (and may be smaller), which gives us an idea of the new step length.

### 3.14

If $\phi(\alpha_{0})$ is large, (3.58) shows that $\alpha_{1}$ can be quite small. Give an example of a function and a step length $\alpha_{0}$ for which this situation arises. (Drastic changes to the estimate of the step length are not desirable, since they indicate that the current interpolant does not provide a good approximation to the function and that it should be modified before being trusted to produce a good step length estimate. In practice, one imposes a lower bound— typically, $\rho = 0.1$—and defines the new step length as $\alpha_{i} = \max (\rho \alpha_{i -1}, \hat{\alpha}_{i} )$, where $\hat{\alpha}_{i}$ is the minimizer of the interpolant.)

### 3.15

Suppose that the sufficient decrease condition (3.6a) is not satisfied at the step lengths $\alpha_{0}$, and $\alpha_{1}$, and consider the cubic interpolating $\phi(0), \phi'(0), \phi(\alpha_{0})$ and $\phi(\alpha_{1})$. By drawing graphs illustrating the two situations that can arise, show that the minimizer of the cubic lies in $[0,\alpha_{1}]$. Then show that if $\phi(0) <\phi (\alpha_{1})$, the minimizer is less than $\frac{2}{3}\alpha_{1}$.

## 第 4 章　Trust-Region Methods

### 4.1

Let $f (x) = 10(x_{2} - x_{1}^{2})^{2} + (1 - x_{1})^{2}$. At $x = (0, -1)$ draw the contour lines of the quadratic model (4.2) assuming that $B$ is the Hessian of $f$. Draw the family of solutions of (4.3) as the trust region radius varies from $\Delta = 0$ to $\Delta = 2.$ Repeat this at $x = (0, 0.5)$.

### 4.2

Write a program that implements the dogleg method. Choose $B_{k}$ to be the exact Hessian. Apply it to solve Rosenbrock's function (2.22). Experiment with the update rule for the trust region by changing the constants in Algorithm 4.1, or by designing your own rules.

### 4.3

Program the trust-region method based on Algorithm 7.2. Choose $B_k$ to be the exact Hessian, and use it to minimize the function

$$
\min f(x)=\sum_{i=1}^n\left[(1-x_{2i-1})^2+10(x_{2i}-x_{2i-1}^2)^2\right]
$$

with $n=10$. Experiment with the starting point and the stopping test for the CG iteration. Repeat the computation with $n=50$. Your program should indicate, at every iteration, whether Algorithm 7.2 encountered negative curvature, reached the trust-region boundary, or met the stopping test.

### 4.4

Theorem 4.5 shows that the sequence $\{\|g\|\}$ has an accumulation point at zero. Show that if the iterates $x$ stay in a bounded set $\mathcal{B}$, then there is a limit point $x_{\infty}$ of the sequence $\{x_{k}\}$ such that $g(x_{\infty}) = 0.$

### 4.5

Show that $\tau_{k}$ defined by (4.12) does indeed identify the minimizer of $m_{k}$ along the direction $-g_{k}$.

### 4.6

The Cauchy–Schwarz inequality states that for any vectors $u$ and $v$, we have

$$
|u^T v|^2\le (u^T u)(v^T v),
$$

with equality only when $u$ and $v$ are parallel. When $B$ is positive definite, use this inequality to show that

$$
\gamma \stackrel{\text{def}}{=}\frac{\|g\|^4}{(g^T B g)(g^T B^{-1}g)}\le 1,
$$

with equality only if $g$ and $Bg$ (and $B^{-1}g$) are parallel.

### 4.7

When $B$ is positive definite, the *double-dogleg method* constructs a path with three line segments from the origin to the full step. The four points that define the path are

- the origin;
- the unconstrained Cauchy step $p^C=-(g^T g)/(g^T B g)g$;
- a fraction of the full step $\bar\gamma p^B=-\bar\gamma B^{-1}g$, for some $\bar\gamma\in(\gamma,1]$, where $\gamma$ is defined in the previous question; and
- the full step $p^B=-B^{-1}g$.

Show that $\|p\|$ increases monotonically along this path. (Note: The double-dogleg method, as discussed in Dennis and Schnabel [92, Section 6.4.2], was for some time thought to be superior to the standard dogleg method, but later testing has not shown much difference in performance.)

### 4.8

Show that (4.43) and (4.44) are equivalent. Hints: Note that

$$
\frac{d}{d\lambda}\left(\frac{1}{\|p(\lambda)\|}\right)
=\frac{d}{d\lambda}\left(\|p(\lambda)\|^2\right)^{-1/2}
=-\frac{1}{2}\left(\|p(\lambda)\|^2\right)^{-3/2}\frac{d}{d\lambda}\|p(\lambda)\|^2,
$$

$$
\frac{d}{d\lambda}\|p(\lambda)\|^2
=-2\sum_{j=1}^n\frac{(q_j^T g)^2}{(\lambda_j+\lambda)^3}
$$

(from (4.39)), and

$$
\|q\|^2=\|R^{-T}p\|^2=p^T(B+\lambda I)^{-1}p
=\sum_{j=1}^n\frac{(q_j^T g)^2}{(\lambda_j+\lambda)^3}.
$$

### 4.9

Derive the solution of the two-dimensional subspace minimization problem in the case where $B$ is positive definite.

### 4.10

Show that if $B$ is any symmetric matrix, then there exists $\lambda \ge 0$ such that $B + \lambda I$ is positive definite.

### 4.11

Verify that the definitions (4.60) for $p_{k}^{S}$ and (4.61) for $\tau_{k}$ are valid for the Cauchy point in the case of an elliptical trust region. (Hint: Using the theory of Chapter 12, we can show that the solution of (4.58) satisfies $g_{k} + \alpha D^{2} p_{k}^{S} = 0$ for some scalar $\alpha \ge 0.)$

### 4.12

The following example shows that the reduction in the model function $m$ achieved by the two-dimensional minimization strategy can be much smaller than that achieved by the exact solution of (4.5). In (4.5), set

$$
g=\left(-\frac{1}{\epsilon},-1,-\epsilon^2\right)^T,
$$

where $\epsilon$ is a small positive number. Set

$$
B=\operatorname{diag}\left(\frac{1}{\epsilon^3},1,\epsilon^3\right),\qquad \Delta=0.5.
$$

Show that the solution of (4.5) has components $\left(O(\epsilon),\frac{1}{2}+O(\epsilon),O(\epsilon)\right)^T$ and that the reduction in the model $m$ is $\frac{3}{8}+O(\epsilon)$. For the two-dimensional minimization strategy, show that the solution is a multiple of $B^{-1}g$ and that the reduction in $m$ is $O(\epsilon)$.

## 第 5 章　Conjugate Gradient Methods

### 5.1

Implement Algorithm 5.2 and use to it solve linear systems in which $A$ is the Hilbert matrix, whose elements are $A_{i, j} = 1/(i + j - 1)$. Set the right-hand-side to $b = (1, 1,..., 1)^{T}$ and the initial point to $x_{0} = 0.$ Try dimensions $n = 5, 8, 12, 20$ and report the number of iterations required to reduce the residual below $10^{-6}$.

### 5.2

Show that if the nonzero vectors $p_{0}, p_{1},..., p_{l}$ satisfy (5.5), where $A$ is symmetric and positive definite, then these vectors are linearly independent. (This result implies that $A$ has at most $n$ conjugate directions.)

### 5.3

Verify the formula (5.7).

### 5.4

Show that if $f(x)$ is a strictly convex quadratic, then the function

$$
h(\sigma)\stackrel{\text{def}}{=}f(x_0+\sigma_0p_0+\cdots+\sigma_{k-1}p_{k-1})
$$

also is a strictly convex quadratic in the variable $\sigma=(\sigma_0,\sigma_1,\ldots,\sigma_{k-1})^T$.

### 5.5

Verify from the formulae (5.14) that (5.17) and (5.18) hold for $k = 1.$

### 5.6

Show that (5.24d) is equivalent to (5.14d).

### 5.7

Let $\{\lambda_{i}, v_{i} \} i = 1, 2,..., n$ be the eigenpairs of the symmetric matrix $A$. Show that the eigenvalues and eigenvectors of $[I + P_{k}(A)A]^{T} A[I + P_{k}(A)A]$ are $\lambda_{i} [1+\lambda_{i} P_{k}(\lambda_{i} )]^{2}$ and $v_{i}$, respectively.

### 5.8

Construct matrices with various eigenvalue distributions (clustered and nonclustered) and apply the CG method to them. Comment on whether the behavior can be explained from Theorem 5.5.

### 5.9

Derive Algorithm 5.3 by applying the standard CG method in the variables $\hat{x}$ and then transforming back into the original variables.

### 5.10

Verify the modified conjugacy condition (5.40).

### 5.11

Show that when applied to a quadratic function, with exact line searches, both the Polak–Ribière formula given by (5.44) and the Hestenes–Stiefel formula given by (5.46) reduce to the Fletcher–Reeves formula (5.41a).

### 5.12

Prove that Lemma 5.6 holds for any choice of $\beta_{k}$ satisfying $|\beta_{k}|\le \beta_{k}^{FR}$.

## 第 6 章　Quasi-Newton Methods

### 6.1

(a) Show that if $f$ is strongly convex, then (6.7) holds for any vectors $x_{k}$ and $x_{k+1}$. (b) Give an example of a function of one variable satisfying $g(0) = -1$ and $g(1) = - \frac{1}{4}$ and show that (6.7) does not hold in this case.

### 6.2

Show that the second strong Wolfe condition (3.7b) implies the curvature condition (6.7).

### 6.3

Verify that (6.19) and (6.17) are inverses of each other.

### 6.4

Use the Sherman–Morrison formula (A.27) to show that (6.24) is the inverse of (6.25).

### 6.5

Prove the statements (ii) and (iii) given in the paragraph following (6.25).

### 6.6

The square root of a matrix $A$ is a matrix $A^{1/2}$ such that $A^{1/2} A^{1/2} = A$. Show that any symmetric positive definite matrix $A$ has a square root, and that this square root is itself symmetric and positive definite. (Hint: Use the factorization $A = U DU^{T}$ (A.16), where $U$ is orthogonal and $D$ is diagonal with positive diagonal elements.)

### 6.7

Use the Cauchy-Schwarz inequality (A.5) to verify that $\mu_{k} \ge 1$, where $\mu_{k}$ is defined by (6.38).

### 6.8

Define $h(t) = 1 - t + \ln t$, and note that $h'(t) = -1 + 1/t, h''(t) = -1/t^{2} < 0$, $h(1) = 0$, and $h'(1) = 0.$ Show that $h(t) \le 0$ for all $t > 0.$

### 6.9

Denote the eigenvalues of the positive definite matrix $B$ by $\lambda_1,\lambda_2,\ldots,\lambda_n$, where $0<\lambda_1\le\lambda_2\le\cdots\le\lambda_n$. Show that the $\psi$ function defined in (6.49) can be written as

$$
\psi(B)=\sum_{i=1}^n(\lambda_i-\ln\lambda_i).
$$

Use this form to show that $\psi(B)>0$.

### 6.10

The object of this exercise is to prove (6.45). (a) Show that $\det (I + x y^{T} ) = 1 + y^{T} x$, where $x$ and $y$ are $n$-vectors. Hint: Assuming that $x\ne 0$, we can find vectors $w_{1}, w_{2},..., w_{n-1}$ such that the matrix $Q$ defined by

$$
Q = [x, w_{1}, w_{2}, . . . , w_{n-1}]
$$

is nonsingular and $x = Qe_{1}$, where $e_{1} = (1, 0, 0,..., 0)^{T}$. If we define

$$
y^{T} Q = (z_{1}, z_{2}, . . . , z_{n}),
$$

then

$$
z_{1} = y^{T} Qe_{1} = y^{T} Q(Q^{-1}x) = y^{T} x,
$$

and

$$
\det (I + x y^{T} ) = \det (Q^{-1}(I + x y^{T} )Q) = \det (I + e_{1} y^{T} Q).
$$

(b) Use a similar technique to prove that

$$
\det (I + x y^{T} + uv^{T} ) = (1 + y^{T} x)(1 + v^{T} u) - (x^{T} v)(y^{T} u).
$$

(c) Use this relation to establish (6.45).

### 6.11

Use the properties of the trace of a symmetric matrix and the formula (6.19) to prove (6.44).

### 6.12

Show that if $f$ satisfies Assumption 6.1 and if the sequence of gradients satisfies $\lim \inf \|\nabla f_{k}\| = 0$, then the whole sequence of iterates $x$ converges to the solution $x^{*}$.

## 第 7 章　Large-Scale Unconstrained Optimization

### 7.1

Code Algorithm 7.5, and test it on the extended Rosenbrock function

$$
f(x)=\sum_{i=1}^{n/2}\left[\alpha(x_{2i}-x_{2i-1}^2)^2+(1-x_{2i-1})^2\right],
$$

where $\alpha$ is a parameter that you can vary (for example, 1 or 100). The solution is $x^*=(1,1,\ldots,1)^T$, $f^*=0$. Choose the starting point as $(-1,-1,\ldots,-1)^T$. Observe the behavior of your program for various values of the memory parameter $m$.

### 7.2

Show that the matrix $\hat{H}_{k+1}$ in (7.21) is singular.

### 7.3

Derive the formula (7.23) under the assumption that line searches are exact.

### 7.4

Consider limited-memory SR1 updating based on (7.30). Explain how the storage can be cut in half if the basic matrix $B_{k}^{0}$ is kept fixed for all $k$. (Hint: Consider the matrix $Q_{k} = [q_{0},..., q_{k-1}] = Y_{k} - B_{0}S_{k}.)$

### 7.5

Write the function defined by

$$
f(x)=x_2x_3e^{x_1+x_3-x_4}+(x_2x_3)^2+(x_3-x_4)
$$

in the form (7.40). In particular, give the definition of each of the compactifying transformations $U_i$.

### 7.6

Does the approximation $B$ obtained by the partially separable quasi-Newton updating (7.38), (7.41) satisfy the secant equation $Bs = y?$

### 7.7

The minimum surface problem is a classical application of the calculus of variations and can be found in many textbooks. We wish to find the surface of minimum area, defined on the unit square, that interpolates a prescribed continuous function on the boundary of the square. In the standard discretization of this problem, the unknowns are the values of the sought-after function $z(x,y)$ on a $q\times q$ rectangular mesh of points over the unit square. More specifically, we divide each edge of the square into $q$ intervals of equal length, yielding $(q+1)^2$ grid points. We label the grid points as

$$
x_{(i-1)(q+1)+1},\ldots,x_{i(q+1)}\qquad\text{for } i=1,2,\ldots,q+1,
$$

so that each value of $i$ generates a line. With each point we associate a variable $z_i$ that represents the height of the surface at this point. For the $4q$ grid points on the boundary of the unit square, the values of these variables are determined by the given function. The optimization problem is to determine the other $(q+1)^2-4q$ variables $z_i$ so that the total surface area is minimized.

A typical subsquare in this partition looks as follows (with corner labels $x_j$, $x_{j+1}$ at the bottom and $x_{j+q+1}$, $x_{j+q+2}$ at the top):

$$
\begin{array}{cc}
x_{j+q+1} & x_{j+q+2}\\
x_j & x_{j+1}
\end{array}
$$

We denote this square by $A_j$ and note that its area is $q^2$. The desired function is $z(x,y)$, and we wish to compute its surface over $A_j$. Calculus books show that the area of the surface is given by

$$
f_j(x)\equiv\iint_{(x,y)\in A_j}\sqrt{1+\left(\frac{\partial z}{\partial x}\right)^2+\left(\frac{\partial z}{\partial y}\right)^2}\,dx\,dy.
$$

Approximate the derivatives by finite differences, and show that $f_j$ has the form

$$
f_j(x)=\frac{1}{q^2}\left[1+\frac{q^2}{2}\left[(x_j-x_{j+q+1})^2+(x_{j+1}-x_{j+q})^2\right]\right]^{\frac{1}{2}}.\tag{7.43}
$$

### 7.8

Compute the gradient of the element function (7.43) with respect to the full vector $x$. Show that it contains at most four nonzeros, and that two of these four nonzero components are negatives of the other two. Compute the Hessian of $f_{j}$, and show that, among the 16 nonzeros, only three different magnitudes are represented. Also show that this Hessian is singular.

## 第 8 章　Calculating Derivatives

### 8.1

Show that a suitable value for the perturbation $\epsilon$ in the central-difference formula is $\epsilon = u^{1/3}$, and that the accuracy achievable by this formula when the values of $f$ contain roundoff errors of size u is approximately $u^{2/3}$. (Use similar assumptions to the ones used to derive the estimate (8.6) for the forward-difference formula.)

### 8.2

Derive a central-difference analogue of the Hessian–vector approximation formula (8.20).

### 8.3

Verify the formula (8.21) for approximating an element of the Hessian using only function values.

### 8.4

Verify that if the Hessian of a function $f$ has nonzero diagonal elements, then its adjacency graph is a subgraph of the intersection graph for $\nabla f$. In other words, show that any arc in the adjacency graph also belongs to the intersection graph.

### 8.5

Draw the adjacency graph for the function $f$ defined by (8.22). Show that the coloring scheme in which node 1 has one color while nodes $2, 3,..., n$ have another color is valid. Draw the intersection graph for $\nabla f$.

### 8.6

Construct the adjacency graph for the function whose Hessian has the nonzero structure

$$
\begin{pmatrix}
\times & \times & \times & \times & & \\
\times & \times & \times & & \times & \\
\times & \times & \times & & & \times \\
\times & & & \times & & \\
& \times & & & \times & \\
& & \times & & & \times
\end{pmatrix}.
$$

and find a valid coloring scheme with just four colors.

### 8.7

Trace the computations performed in the forward mode for the function $f (x)$ in (8.26), expressing the intermediate derivatives $\nabla x_{i}, i = 4, 5,..., 9$ in terms of quantities available at their parent nodes and then in terms of the independent variables $x_{1}, x_{2}, x_{3}$.

### 8.8

Formula (8.30) showed the gradient operations associated with scalar division. Derive similar formulae for the following operations:

$$
(s, t) \to s + t \quad\text{addition;}\qquad t \to e^{t} \quad\text{exponentiation;}
$$

$$
t \to \tan(t) \quad\text{tangent;}\qquad (s, t) \to s^{t}.
$$

### 8.9

By calculating the partial derivatives $\partial x_{j} /\partial x_{i}$ for the function (8.26) from the expressions (8.27), verify the numerical values for the arcs in Figure 8.3 for the evaluation point $x = (1, 2,\pi/ 2)^{T}$. Work through the remaining details of the reverse sweep process, indicating the order in which the nodes become finalized.

### 8.10

Using (8.33) as a guide, describe the reverse sweep operations corresponding to the following elementary operations in the forward sweep:

$$
x_{k} \leftarrow x_{i} x_{j} multiplication;
$$

$$
x_{k} \leftarrow \cos (x_{i} ) cosine.
$$

In each case, compare the arithmetic workload in the reverse sweep to the workload required for the forward sweep.

### 8.11

Define formulae similar to (8.37) for accumulating the first derivatives $D_{p}x_{i}$ and the second derivatives $D_{pq} x_{i}$ when $x_{i}$ is obtained from the following three binary operations: $x_{i} = x_{j} - x_{k}, x_{i} = x_{j} x_{k}$, and $x_{i} = x_{j} /x_{k}$.

### 8.12

By using the definitions (8.28) of $D_{p}x_{i}$ and (8.36) of $D_{pq} x_{i}$, verify the differentiation formulae (8.38) for the unitary operation $x_{i} = L(x_{j} )$.

### 8.13

Let $a \in \mathbb{R}^{n}$ be a fixed vector and define $f$ as $f (x) = \frac{1}{2} x^{T} x + a^{T} x^{2}$. Count the number of operations needed to evaluate $f, \nabla f, \nabla^{2} f$, and the Hessian–vector product $\nabla^{2} f (x) p$ for an arbitrary vector $p$.

## 第 9 章　Derivative-Free Optimization

### 9.1

Prove Lemma 9.1.

### 9.2

(a) Verify that the number of interpolation conditions to uniquely determine the coefficients in (9.6) are $q = \frac{1}{2}(n + 1)(n + 2)$. (b) Verify that the number of vertices and midpoints of the edges of a nondegenerate simplex in $\mathbb{R}^{n}$ add up to $q = \frac{1}{2}(n + 1)(n + 2)$ and can therefore be used as the initial interpolation set in a DFO algorithm. (c) How many interpolation conditions would be required to determine the coefficients in (9.6) if the matrix $G$ were identically 0? How many if $G$ were diagonal? How many if $G$ were tridiagonal?

### 9.3

Describe conditions on the vectors $s^{l}$ that guarantee that the model (9.14) is uniquely determined.

### 9.4

Consider the determination of a quadratic function in two variables. (a) Show that six points on a line do not determine the quadratic. (b) Show that six points in a circle in the plane do not uniquely determine the quadratic.

### 9.5

Use induction to show that at the end of the outer iteration $k$ of Algorithm 9.3, the directions $p_{n-k}, p_{n-k+1},..., p_{n}$ are conjugate. Use this fact to show that if the step lengths $\alpha_{i}$ in Algorithm 9.3 are never zero, the iteration terminates at the minimizer of (9.25) after at most $n$ outer iterations.

### 9.6

Write a program that computes the one-dimensional minimizer of a strictly convex quadratic function $f$ along a direction $p$ using quadratic interpolation. Describe the formulas used in your program.

### 9.7

Find the quadratic function

$$
m(x_1, x_2) = f + g_1 x_1 + g_2 x_2 + \frac{1}{2}G_{11}^2 x_1^2 + G_{12}x_1x_2 + \frac{1}{2}G_{22}^2 x_2^2
$$

that interpolates the following data: $x_0 = y^1 = (0, 0)^T$, $y^2 = (1, 0)^T$, $y^3 = (2, 0)^T$, $y^4 = (1, 1)^T$, $y^5 = (0, 2)^T$, $y^6 = (0, 1)^T$, and $f(y^1) = 1$, $f(y^2) = 2.0084$, $f(y^3) = 7.0091$, $f(y^4) = 1.0168$, $f(y^5) = -0.9909$, and $f(y^6) = -0.9916$.

### 9.8

Find the value of $\delta$ for which the coordinate generating set (9.23) satisfies the property (9.21).

### 9.9

Show that $\kappa(\mathcal{D}_{k}) = 0$, where $\kappa(\cdot)$ is defined by (9.21) and $\mathcal{D}_{k} =\{ e_{i}, -e_{i} \}$ for any $i = 1, 2,..., n$.

### 9.10

(Hard) Prove that the generating set (9.24) satisfies the property (9.21) for a certain value $\delta> 0$, and find this value of $\delta$.

### 9.11

Justify the statement that the average function value at the Nelder–Mead simplex points will decrease over one step if any of the points $\bar{x}(-1), \bar{x}(-2), \bar{x}(- \frac{1}{2}), \bar{x}( \frac{1}{2})$ are adopted as a replacement for $x_{n+1}$.

### 9.12

Show that if $f$ is a convex function, the shrinkage step in the Nelder–Mead simplex method will not increase the average value of the function over the simplex vertices defined by (9.29). Show that unless $f (x_{1}) = f (x_{2}) =\cdot \cdot \cdot= f (x_{n+1})$, the average value will in fact decrease.

### 9.13

Suppose for the $f$ defined in (9.2), we define the approximate gradient $\nabla_\epsilon f(x)$ by the forward-difference formula

$$
\nabla_\epsilon f(x) = \left[ \frac{f(x + \epsilon e_i) - f(x)}{\epsilon} \right]_{i=1,2,\ldots,n}
$$

rather than the central-difference formula (9.3). (This formula requires only half as many function evaluations but is less accurate.) For this definition, prove the following variant of Lemma 9.1: Suppose that $\nabla h(x)$ is Lipschitz continuous in a neighborhood of the box $\{z \mid z \ge x,\ \|z - x\|_\infty \le \epsilon\}$ with Lipschitz constant $L_h$. Then we have

$$
\|\nabla_\epsilon f(x) - \nabla h(x)\|_\infty \le L_h \epsilon + \frac{\eta(x; \epsilon)}{\epsilon},
$$

where $\eta(x; \epsilon)$ is redefined as follows:

$$
\eta(x; \epsilon) = \sup_{z \ge x,\ \|z - x\|_\infty \le \epsilon} |\phi(z)|.
$$

## 第 10 章　Least-Squares Problems

### 10.1

Let $J$ be an $m \times n$ matrix with $m \ge n$, and let $y \in \mathbb{R}^{m}$ be a vector. (a) Show that $J$ has full column rank if and only if $J^{T} J$ is nonsingular. (b) Show that $J$ has full column rank if and only if $J^{T} J$ is positive definite.

### 10.2

Show that the function $f (x)$ in (10.13) is convex.

### 10.3

Show that (a) if $Q$ is an orthogonal matrix, then $\|Qx\| = \|x\|$ for any vector $x$; (b) the matrices $\bar{R}$ in (10.15) and $R$ in (10.17) are identical if $\Pi = I$, provided that $J$ has full column $\operatorname{rank} n$.

### 10.4

(a) Show that $x^{*}$ defined in (10.22) is a minimizer of (10.13). (b) Find $\|x^{*}\|$ and conclude that this norm is minimized when $\tau_{i} = 0$ for all $i$ with $\sigma_{i} = 0.$

### 10.5

Suppose that each residual function $r_{j}$ and its gradient are Lipschitz continuous with Lipschitz constant $L$, that is,

$$
\|r_{j} (x) - r_{j} (\tilde{x})\| \le L\|x -\tilde{x}\|, \|\nabla r_{j} (x) - \nabla r_{j} (\tilde{x})\| \le L\|x -\tilde{x}\|
$$

for all $j = 1, 2,..., m$ and all $x, \tilde{x} \in \mathcal{D}$, where $\mathcal{D}$ is a compact subset of $\mathbb{R}^{n}$. Assume also that the $r_{j}$ are bounded on $\mathcal{D}$, that is, there exists $M > 0$ such that $|r_{j} (x)|\le M$ for all $j = 1, 2,..., m$ and all $x \in \mathcal{D}$. Find Lipschitz constants for the Jacobian $J (10.3)$ and the gradient $\nabla f (10.4)$ over $\mathcal{D}$.

### 10.6

Express the solution $p$ of (10.33) in terms of the singular-value decomposition of $J(x)$ and the scalar $\lambda$. Express its squared-norm $\|p\|^2$ in these same terms, and show that

$$
\lim_{\lambda \to 0} p = \sum_{\sigma_i \ne 0} \frac{u_i^T r}{\sigma_i} v_i.
$$

## 第 11 章　Nonlinear Equations

### 11.1

Show that for any vector $s \in \mathbb{R}^n$, we have

$$
\left\| \frac{s s^T}{s^T s} \right\| = 1,
$$

where $\|\cdot\|$ denotes the Euclidean matrix norm.

### 11.2

Consider the function $r: \mathbb{R} \to \mathbb{R}$ defined by $r(x) = x^{q}$, where $q$ is an integer greater than 2. Note that $x^{*} = 0$ is the sole root of this function and that it is degenerate. Show that Newton's method converges Q-linearly, and find the value of the convergence ratio $r$ in (A.34).

### 11.3

Show that Newton's method applied to the function $r(x) = -x^{5} + x^{3} + 4x$ starting from $x_{0} = 1$ produces the cyclic behavior described in the text. Find the roots of this function, and check that they are nondegenerate.

### 11.4

For the scalar function $r(x) = \sin (5x) - x$, show that the sum-of-squares merit function has infinitely many local minima, and find a general formula for such points.

### 11.5

When $r: \mathbb{R}^n \to \mathbb{R}^n$, show that the function

$$
\phi(\lambda) = \|(J^T J + \lambda I)^{-1} J^T r\|
$$

is monotonically decreasing in $\lambda$ unless $J^T r = 0$. (Hint: Use the singular-value decomposition of $J$.)

### 11.6

Prove part (iii) of Theorem 11.3.

### 11.7

Consider a line-search Newton method in which the step length $\alpha_k$ is chosen to be the exact minimizer of the merit function $f(\cdot)$; that is,

$$
\alpha_k = \arg\min_\alpha f(x_k - \alpha J_k^{-1} r_k).
$$

Show that if $J(x)$ is nonsingular at the solution $x^*$, then $\alpha_k \to 1$ as $x_k \to x^*$.

### 11.8

Let $J \in \mathbb{R}^{n\times m}$ and $r \in \mathbb{R}^{n}$ and suppose that $J J^{T} r = 0.$ Show that $J^{T} r = 0.$ (Hint: This doesn't even take one line!)

### 11.9

Suppose we replace the assumption of $x_{k} \to x^{*}$ in Theorem 11.8 by an assumption that the nondegenerate solution $x^{*}$ is a limit point of $x^{*}$. By adding some logic to the proof of this result, show that in fact $x^{*}$ is the only possible limit point of the sequence. (Hint: Show that $\|J_{k+1}^{-1} r_{k+1}\| \le \frac{1}{2}\|J_{k}^{-1}r_{k}\|$ for all $k$ sufficiently large, and hence that for any constant $\epsilon> 0$, the sequence $\{x_{k}\}$ satisfies $\|x_{k} - x^{*}\| \le \epsilon$ for all $k$ sufficiently large.)

### 11.10

Consider the following modification of our example of failure of continuation methods:

$$
r(x) = x^{2} - 1, a = \frac{1}{2}.
$$

Show that for this example there is a zero path for $H (x,\lambda ) = \lambda(x^{2} - 1) + (1 - \lambda)(x - a)$ that connects $( \frac{1}{2}, 0)$ to $(1, 1)$, so that continuation methods should work for this choice of starting point.

## 第 12 章　Theory of Constrained Optimization

### 12.1

The following example from [268] with a single variable $x \in \mathbb{R}$ and a single equality constraint shows that strict local solutions are not necessarily isolated. Consider

$$
\min_x\ x^2 \quad \text{subject to}\quad c(x) = 0, \qquad c(x) = \begin{cases} x^6 \sin(1/x) = 0 & \text{if } x \ne 0, \\ 0 & \text{if } x = 0. \end{cases}
$$

(a) Show that the constraint function is twice continuously differentiable at all $x$ (including at $x = 0$) and that the feasible points are $x = 0$ and $x = 1/(k\pi)$ for all nonzero integers $k$. (b) Verify that each feasible point except $x = 0$ is an isolated local solution by showing that there is a neighborhood $\mathcal{N}$ around each such point within which it is the only feasible point. (c) Verify that $x = 0$ is a global solution and a strict local solution, but not an isolated local solution.

### 12.2

Is an isolated local solution necessarily a strict local solution? Explain.

### 12.3

Does problem (12.4) have a finite or infinite number of local solutions? Use the first-order optimality conditions (12.34) to justify your answer.

### 12.4

If $f$ is convex and the feasible region $\mathcal{X}$ is convex, show that local solutions of the problem (12.3) are also global solutions. Show that the set of global solutions is convex. (Hint: See Theorem 2.5.)

### 12.5

Let $v: \mathbb{R}^n \to \mathbb{R}^m$ be a smooth vector function and consider the unconstrained optimization problems of minimizing $f(x)$ where

$$
f(x) = \|v(x)\|_\infty, \qquad f(x) = \max_{i=1,2,\ldots,m} v_i(x).
$$

Reformulate these (generally nonsmooth) problems as smooth constrained optimization problems.

### 12.6

Can you perform a smooth reformulation as in the previous question when $f$ is defined by

$$
f(x) = \min_{i=1,2,\ldots,m} f_i(x)?
$$

(N.B. "min" not "max.") Why or why not?

### 12.7

Show that the vector defined by (12.15) satisfies (12.14) when the first-order optimality condition (12.10) is not satisfied.

### 12.8

Verify that for the sequence $\{z_k\}$ defined by (12.30), the function $f(x) = x_1 + x_2$ satisfies $f(z_{k+1}) > f(z_k)$ for $k = 2, 3, \ldots$. (Hint: Consider the trajectory $z(s) = (-\sqrt{2 - 1/s^2}, -1/s)^T$ and show that the function $h(s) \stackrel{\text{def}}{=} f(z(s))$ has $h'(s) > 0$ for all $s \ge 2$.)

### 12.9

Consider the problem (12.9). Specify *two* feasible sequences that approach the maximizing point $(1, 1)^{T}$, and show that neither sequence is a decreasing sequence for $f$.

### 12.10

Verify that neither the LICQ nor the MFCQ holds for the constraint set defined by (12.32) at $x^{*} = (0, 0)^{T}$.

### 12.11

Consider the feasible set $\mathcal{X}$ in $\mathbb{R}^{2}$ defined by $x_{2} \ge 0, x_{2} \le x_{1}^{2}$. (a) For $x^{*} = (0, 0)^{T}$, write down $T_{6}(x^{*})$ and $\mathcal{F}(x^{*})$. (b) Is LICQ satisfied at $x^{*}?$ Is MFCQ satisfied? (c) If the objective function is $f (x) = -x_{2}$, verify that that KKT conditions (12.34) are satisfied at $x^{*}$. (d) Find a feasible sequence $\{z_{k}\}$ approaching $x^{*}$ with $f (z_{k}) < f (x^{*})$ for all $k$.

### 12.12

It is trivial to construct an example of a feasible set and a feasible point $x^{*}$ at which the LICQ is satisfied but the constraints are nonlinear. Give an example of the reverse situation, that is, where the active constraints are linear but the LICQ is not satisfied.

### 12.13

Show that for the feasible region defined by

$$
(x_{1} - 1)^{2} + (x_{2} - 1)^{2} \le 2,
$$

$$
(x_{1} - 1)^{2} + (x_{2} + 1)^{2} \le 2,
$$

$$
x_{1} \ge 0,
$$

the MFCQ is satisfied at $x^{*} = (0, 0)^{T}$ but the LICQ is not satisfied.

### 12.14

Consider the half space defined by $H =\{ x \in \mathbb{R}^{n} | a^{T} x + \alpha \ge 0\}$ where $a \in \mathbb{R}^{n}$ and $\alpha \in \mathbb{R}$ are given. Formulate and solve the optimization problem for finding the point $x$ in $H$ that has the smallest Euclidean norm.

### 12.15

Consider the following modification of (12.36), where $t$ is a parameter to be fixed prior to solving the problem:

$$
\min_x \left(x_1 - \frac{3}{2}\right)^2 + (x_2 - t)^4 \quad \text{subject to}\quad \begin{bmatrix} 1 - x_1 - x_2 \\ 1 - x_1 + x_2 \\ 1 + x_1 - x_2 \\ 1 + x_1 + x_2 \end{bmatrix} \ge 0.
$$

(a) For what values of $t$ does the point $x^* = (1, 0)^T$ satisfy the KKT conditions? (b) Show that when $t = 1$, only the first constraint is active at the solution, and find the solution.

### 12.16

(Fletcher [101]) Solve the problem

$$
\min_x\ x_1 + x_2 \quad \text{subject to}\quad x_1^2 + x_2^2 = 1.
$$

by eliminating the variable $x_2$. Show that the choice of sign for a square root operation during the elimination process is critical; the "wrong" choice leads to an incorrect answer.

### 12.17

Prove that when the KKT conditions (12.34) and the LICQ are satisfied at a point $x^{*}$, the Lagrange multiplier $\lambda^{*}$ in (12.34) is unique.

### 12.18

Consider the problem of finding the point on the parabola $y = \frac{1}{5}(x - 1)^{2}$ that is closest to $(x, y) = (1, 2)$, in the Euclidean norm sense. We can formulate this problem as

$$
\min f (x, y) = (x - 1)^{2} + (y - 2)^{2} \;\text{subject to}\; (x - 1)^{2} = 5y.
$$

(a) Find all the KKT points for this problem. Is the LICQ satisfied? (b) Which of these points are solutions? (c) By directly substituting the constraint into the objective function and eliminating the variable $x$, we obtain an unconstrained optimization problem. Show that the solutions of this problem cannot be solutions of the original problem.

### 12.19

Consider the problem

$$
\min_{x \in \mathbb{R}^2}\ f(x) = -2x_1 + x_2 \quad \text{subject to}\quad \begin{cases} (1 - x_1)^3 - x_2 \ge 0 \\ x_2 + 0.25x_1^2 - 1 \ge 0. \end{cases}
$$

The optimal solution is $x^* = (0, 1)^T$, where both constraints are active. (a) Do the LICQ hold at this point? (b) Are the KKT conditions satisfied? (c) Write down the sets $\mathcal{F}(x^*)$ and $\mathcal{C}(x^*, \lambda^*)$. (d) Are the second-order necessary conditions satisfied? Are the second-order sufficient conditions satisfied?

### 12.20

Find the minima of the function $f (x) = x_{1}x_{2}$ on the unit circle $x_{1}^{2} + x_{2}^{2} = 1.$ Illustrate this problem geometrically.

### 12.21

Find the *maxima* of $f (x) = x_{1}x_{2}$ over the unit disk defined by the inequality constraint $1 - x_{1}^{2} - x_{2}^{2} \ge 0.$

### 12.22

Show that for (12.1), the feasible set $\mathcal{X}$ is convex if $c_{i}, i \in \mathcal{E}$ are linear functions and $-c_{i}, i \in \mathcal{I}$ are convex functions.

## 第 13 章　Linear Programming: The Simplex Method

### 13.1

Convert the following linear program to standard form:

$$
\max_{x, y}\ c^T x + d^T y \quad \text{subject to}\quad A_1 x = b_1, \quad A_2 x + B_2 y \le b_2, \quad l \le y \le u,
$$

where there are no explicit bounds on $x$.

### 13.2

Verify that the dual of (13.8) is the original primal problem (13.1).

### 13.3

Complete the proof of Theorem 13.1 by showing that if the dual (13.7) is unbounded above, the primal (13.1) must be infeasible.

### 13.4

Theorem 13.1 does not exclude the possibility that both primal and dual are infeasible. Give a simple linear program for which such is the case.

### 13.5

Show that the dual of the linear program

$$
\min c^{T} x \;\text{subject to}\; Ax \ge b, x \ge 0,
$$

is

$$
\max b^{T} \lambda \;\text{subject to}\; A^{T} \lambda \le c, \lambda \ge 0.
$$

### 13.6

Show that when $m \le n$ and the rows of $A$ are linearly dependent in (13.1), then the matrix $B$ in (13.13) is singular, and therefore there are no basic feasible points.

### 13.7

Consider the overdetermined linear system $Ax = b$ with $m$ rows and $n$ columns $(m > n)$. When we apply Gaussian elimination with complete pivoting to $A$, we obtain

$$
PAQ = L \begin{bmatrix} U_{11} & U_{12} \\ 0 & 0 \end{bmatrix},
$$

where $P$ and $Q$ are permutation matrices, $L$ is $m \times m$ lower triangular, $U_{11}$ is $\tilde{m} \times \tilde{m}$ upper triangular and nonsingular, $U_{12}$ is $\tilde{m} \times (n - \tilde{m})$, and $\tilde{m} \le n$ is the rank of $A$. (a) Show that the system $Ax = b$ is feasible if the last $m - \tilde{m}$ components of $L^{-1}Pb$ are zero, and infeasible otherwise. (b) When $\tilde{m} = n$, find the unique solution of $Ax = b$. (c) Show that the reduced system formed from the first $\tilde{m}$ rows of $PA$ and the first $\tilde{m}$ components of $Pb$ is equivalent to $Ax = b$ (i.e., a solution of one system also solves the other).

### 13.8

Verify formula (13.37).

### 13.9

Consider the following linear program:

$$
\min -5x_{1} - x_{2} \;\text{subject to}\;
$$

$$
x_{1} + x_{2} \le 5,
$$

$$
2x_{1} + (1/2)x_{2} \le 8,
$$

$$
x \ge 0.
$$

(a) Add slack variables $x_{3}$ and $x_{4}$ to convert this problem to standard form. (b) Using Procedure 13.1, solve this problem using the simplex method, showing at each step the basis and the vectors $\lambda, s_{N}$, and $x_{B}$, and the value of the objective function. (The initial choice of $\mathcal{B}$ for which $x_{B} \ge 0$ should be obvious once you have added the slacks in part (a).)

### 13.10

Calculate the values of $l_{52}, l_{53}, l_{54}$, and $\hat{w}_{2}$ in (13.30), by equating the last row of $L_{1}U_{1}$ to the last row of the matrix in (13.29).

### 13.11

By extending the procedure (13.27) appropriately, show how the factorization (13.31) can be used to solve linear systems with coefficient matrix $B^{+}$ efficiently.

## 第 14 章　Linear Programming: Interior-Point Methods

### 14.1

This exercise illustrates the fact that the bounds $(x, s) \ge 0$ are essential in relating solutions of the system (14.4a) to solutions of the linear program (14.1) and its dual. Consider the following linear program in $\mathbb{R}^2$:

$$
\min x_1 \quad \text{subject to}\quad x_1 + x_2 = 1, \quad (x_1, x_2) \ge 0.
$$

Show that the primal-dual solution is

$$
x^* = \begin{pmatrix} 0 \\ 1 \end{pmatrix}, \quad \lambda^* = 0, \quad s^* = \begin{pmatrix} 1 \\ 0 \end{pmatrix}.
$$

Also verify that the system $F(x, \lambda, s) = 0$ has the spurious solution

$$
x = \begin{pmatrix} 1 \\ 0 \end{pmatrix}, \quad \lambda = 1, \quad s = \begin{pmatrix} 0 \\ -1 \end{pmatrix},
$$

which has no relation to the solution of the linear program.

### 14.2

(i) Show that $\mathcal{N}_{2}(\theta_{1}) \subset \mathcal{N}_{2}(\theta_{2})$ when $0 \le \theta_{1} <\theta_{2} < 1$ and that $\mathcal{N}_{-\infty}(\gamma_{1}) \subset \mathcal{N}_{-\infty}(\gamma_{2})$ for $0 <\gamma_{2} \le \gamma_{1} \le 1.$ (ii) Show that $\mathcal{N}_{2}(\theta) \subset \mathcal{N}_{-\infty}(\gamma )$ if $\gamma \le 1 - \theta$.

### 14.3

Given an arbitrary point $(x,\lambda, s) \in \mathcal{F}^{o}$, find the range of $\gamma$ values for which $(x,\lambda, s) \in \mathcal{N}_{-\infty}(\gamma )$. (The range depends on $x$ and $s.)$

### 14.4

For $n = 2$, find a point $(x, s) > 0$ for which the condition

$$
\|X Se - \mu e\|_{2} \le \theta \mu
$$

is *not* satisfied for any $\theta \in [0, 1)$.

### 14.5

Prove that the neighborhoods $\mathcal{N}_{-\infty}(1)$ (see (14.18)) and $\mathcal{N}_{2}(0)$ (see (14.17)) coincide with the central path $\mathcal{C}$.

### 14.6

In the long-step path-following method (Algorithm 14.2), give a procedure for calculating the maximum value of $\alpha$ such that (14.20) is satisfied.

### 14.7

Show that $\mathcal{N}_{\rho}$ defined by (14.46) has the property (14.45a).

### 14.8

Prove that the coefficient matrix in (14.16) is nonsingular if and only if $A$ has full row rank.

### 14.9

Given $(\Delta x, \Delta\lambda, \Delta s)$ satisfying (14.10), prove (14.23).

### 14.10

Given an iterate $(x^{k},\lambda^{k}, s^{k})$ with $(x^{k}, s^{k}) > 0$, show that the quantities $\alpha_{\max }^{pri}$ and $\alpha_{\max }^{dual}$ defined by (14.36) are the largest values of $\alpha$ such that $x^{k} + \alpha\Delta x^{k} \ge 0$ and $s^{k} + \alpha\Delta s^{k} \ge 0$, respectively.

### 14.11

Verify (14.37).

### 14.12

Given that $X$ and $S$ are diagonal with positive diagonal elements, show that the coefficient matrix in (14.44a) is symmetric and positive definite if and only if $A$ has full row rank. Does this result continue to hold if we replace $D$ by a diagonal matrix in which exactly $m$ of the diagonal elements are positive and the remainder are zero? (Here $m$ is the number of rows of $A.)$

### 14.13

Given a point $(x, \lambda, s)$ with $(x, s) > 0$, consider the trajectory $\mathcal{H}$ defined by

$$
F(\hat{x}(\tau), \hat{\lambda}(\tau), \hat{s}(\tau)) = \begin{bmatrix} (1 - \tau)(A^T \lambda + s - c) \\ (1 - \tau)(Ax - b) \\ (1 - \tau)XSe \end{bmatrix}, \qquad (\hat{x}(\tau), \hat{s}(\tau)) \ge 0,
$$

for $\tau \in [0, 1]$, and note that $(\hat{x}(0), \hat{\lambda}(0), \hat{s}(0)) = (x, \lambda, s)$, while the limit of $(\hat{x}(\tau), \hat{\lambda}(\tau), \hat{s}(\tau))$ as $\tau \uparrow 1$ will lie in the primal-dual solution set of the linear program. Find equations for the first, second, and third derivatives of $\mathcal{H}$ with respect to $\tau$ at $\tau = 0$. Hence, write down a Taylor series approximation to $\mathcal{H}$ near the point $(x, \lambda, s)$.

### 14.14

Consider the following linear program, which contains "free variables" denoted by $y$:

$$
\min c^{T} x + d^{T} y, \;\text{subject to}\; A_{1}x + A_{2} y = b, x \ge 0.
$$

By introducing Lagrange multipliers $\lambda$ for the equality constraints and $s$ for the bounds $x \ge 0$, write down optimality conditions for this problem in an analogous fashion to (14.3). Following (14.4) and (14.16), use these conditions to derive the general step equations for a primal-dual interior-point method. Express these equations in augmented system form analogously to (14.42) and explain why it is not possible to reduce further to a formulation like (14.44) in which the coefficient matrix is symmetric positive definite.

### 14.15

Program Algorithm 14.3 in Matlab. Choose $\eta = 0.99$ uniformly in (14.38). Test your code on a linear programming problem (14.1) generated by choosing $A$ randomly, and then setting $x$, $s$, $b$, and $c$ as follows:

$$
x_i = \begin{cases} \text{random positive number} & i = 1, 2, \ldots, m, \\ 0 & i = m+1, m+2, \ldots, n, \end{cases}
$$

$$
s_i = \begin{cases} \text{random positive number} & i = m+1, m+2, \ldots, n, \\ 0 & i = 1, 2, \ldots, m, \end{cases}
$$

$$
\lambda = \text{random vector}, \qquad c = A^T \lambda + s, \qquad b = Ax.
$$

Choose the starting point $(x^0, \lambda^0, s^0)$ with the components of $x^0$ and $s^0$ set to large positive values.

### 14.17

Show that the solutions of the problems (14.39) are given explicitly by (14.40).

## 第 15 章　Fundamentals of Constrained Optimization

### 15.1

In Example 15.1, consider these three choices of the working set: $\mathcal{W} =\{ 3\}$, $\mathcal{W} =\{ 1, 2\}, \mathcal{W} =\{ 2, 3\}$. Show that none of these working sets are the optimal active set for (15.5).

### 15.2

For the problem in Example 15.3, perform simple elimination of the variables $x_{2}$ and $x_{5}$ to obtain an unconstrained problem in the remaining variables $x_{1}, x_{3}, x_{4}$, and $x_{6}$. Similarly to (15.12), express the eliminated variables explicitly in terms of the retained variables.

### 15.3

Do the following problems have solutions? Explain.

$$
\min x_{1} + x_{2} \;\text{subject to}\; x_{1}^{2} + x_{2}^{2} = 2, 0 \le x_{1} \le 1, 0 \le x_{2} \le 1;
$$

$$
\min x_{1} + x_{2} \;\text{subject to}\; x_{1}^{2} + x_{2}^{2} \le 1, x_{1} + x_{2} = 3;
$$

$$
\min x_{1}x_{2} \;\text{subject to}\; x_{1} + x_{2} = 2.
$$

### 15.4

Show that if in Example 15.2 we eliminate $x$ in terms of $y$, then the correct solution of the problem is obtained by performing unconstrained minimization.

### 15.5

Show that the basis matrices (15.15) are linearly independent.

### 15.6

Show that the particular solution $Q_{1} R^{-T} \Pi^{T} b$ of $Ax = b$ is identical to $A^{T} (A A^{T} )^{-1}b$.

### 15.7

In this exercise we compute basis matrices that attempt to compromise between the orthonormal basis (15.22) and simple elimination (15.15). We assume that the basis matrix is given by the first $m$ columns of $A$, so that $P = I$ in (15.7), and define

$$
Y = \begin{bmatrix} I \\ (B^{-1}N)^T \end{bmatrix}, \qquad Z = \begin{bmatrix} -B^{-1}N \\ I \end{bmatrix}. \tag{15.37}
$$

(a) Show that the columns of $Y$ and $Z$ are no longer of norm 1 and that the relations $AZ = 0$ and $Y^T Z = 0$ hold. Therefore, the columns of $Y$ and $Z$ form a linearly independent set, showing that (15.37) is a valid choice of the basis matrices. (b) Show that the particular solution $Y(AY)^{-1}b$ defined by this choice of $Y$ is, as in the orthogonal factorization approach, the minimum-norm solution of $Ax = b$. More specifically, show that

$$
Y(AY)^{-1} = A^T(AA^T)^{-1}.
$$

It follows that the matrix $Y(AY)^{-1}$ is independent of the choice of basis matrix $B$ in (15.7), and its conditioning is determined by that of $A$ alone. (Note, however, that the matrix $Z$ still depends explicitly on $B$, so a careful choice of $B$ is needed to ensure well conditioning in this part of the computation.)

### 15.8

Verify that by adding the inequality constraint $3x_{1} + 2x_{3} \ge 1$ to the problem (15.11), the elimination (15.12) transforms the problem into one of minimizing the function (15.13) subject to the inequality constraint (15.23).

## 第 16 章　Quadratic Programming

### 16.1

(a) Solve the following quadratic program and illustrate it geometrically.

$$
\min f(x) = 2x_1 + 3x_2 + 4x_1^2 + 2x_1x_2 + x_2^2 \quad \text{subject to}\quad x_1 - x_2 \ge 0, \quad x_1 + x_2 \le 4, \quad x_1 \le 3.
$$

(b) If the objective function is redefined as $q(x) = -f(x)$, does the problem have a finite minimum? Are there local minimizers?

### 16.2

The problem of finding the shortest distance from a point $x_{0}$ to the hyperplane $\{x | Ax = b\}$, where $A$ has full row rank, can be formulated as the quadratic program

$$
\min \frac{1}{2}(x - x_{0})^{T} (x - x_{0}) \;\text{subject to}\; Ax = b.
$$

Show that the optimal multiplier is

$$
\lambda^{*} = (A A^{T} )^{-1}(b - Ax_{0})
$$

and that the solution is

$$
x^{*} = x_{0} + A^{T} (A A^{T} )^{-1}(b - Ax_{0}).
$$

Show that in the special case in which $A$ is a row vector, the shortest distance from $x_{0}$ to the solution set of $Ax = b$ is $|b - Ax_{0}|/\|A\|_{2}$.

### 16.3

Use Theorem 12.1 to verify that the first-order necessary conditions for (16.3) are given by (16.4).

### 16.4

Suppose that $G$ is positive semidefinite in (16.1) and that $x^{*}$ satisfies the KKT conditions (16.37) for some $\lambda_{i}^{*}, i \in \mathcal{A}(x^{*})$. Suppose in addition that second-order sufficient conditions are satisfied, that is, $Z^{T} G Z$ is positive definite where the columns of $Z$ span the null space of the active constraint Jacobian matrix. Show that $x^{*}$ is in fact the unique global solution for (16.1), that is, $q(x) > q(x^{*})$ for all feasible $x$ with $x\ne x^{*}$.

### 16.5

Verify that the inverse of the KKT matrix is given by (16.16).

### 16.6

Use Theorem 12.6 to show that if the conditions of Lemma 16.1 hold, then the second-order sufficient conditions for (16.3) are satisfied by the vector pair $(x^{*},\lambda^{*})$ that satisfies (16.4).

### 16.7

Consider (16.3) and suppose that the projected Hessian matrix $Z^{T} G Z$ has a negative eigenvalue; that is, $u^{T} Z^{T} G Zu < 0$ for some vector $u$. Show that if there exists any vector pair $(x^{*},\lambda^{*})$ that satisfies (16.4), then the point $x^{*}$ is only a stationary point of (16.3) and not a local minimizer. (Hint: Consider the function $q(x^{*} + \alpha Zu)$ for $\alpha\ne 0$, and use an expansion like that in the proof of Theorem 16.2.)

### 16.8

By using the QR factorization and a permutation matrix, show that for a full-rank $m \times n$ matrix $A$ (with $m < n$) one can find an orthogonal matrix $Q$ and an $m \times m$ upper triangular matrix $\hat{U}$ such that $AQ = \begin{bmatrix} 0 & \hat{U} \end{bmatrix}$. (Hint: Start by applying the standard QR factorization to $A^T$.)

### 16.9

Verify that the first-order conditions for optimality of (16.1) are equivalent to (16.37) when we make use of the active-set definition (16.36).

### 16.10

For each of the alternative choices of initial working set $\mathcal{W}_{0}$ in the example (16.49) (that is, $\mathcal{W}_{0} =\{ 3\}, \mathcal{W}_{0} =\{ 5\}$, and $\mathcal{W}_{0} = \emptyset)$ work through the first two iterations of Algorithm 16.3.

### 16.11

Program Algorithm 16.3, and use it to solve the problem

$$
\min x_{1}^{2} + 2x_{2}^{2} - 2x_{1} - 6x_{2} - 2x_{1}x_{2}
$$

$$
\;\text{subject to}\; \frac{1}{2}x_{1} + \frac{1}{2}x_{2} \le 1, -x_{1} + 2x_{2} \le 2, x_{1}, x_{2} \ge 0.
$$

Choose three initial starting points: one in the interior of the feasible region, one at a vertex, and one at a non-vertex point on the boundary of the feasible region.

### 16.12

Show that the operator $P$ defined by (16.27) is independent of the choice of null-space basis $Z$. (Hint: First show that any null-space basis $Z$ can be written as $Z = Q B$ where $Q$ is an orthogonal basis and $B$ is a nonsingular matrix.)

### 16.13

(a) Show that the the computation of the preconditioned residual $g^{+}$ in (16.28d) can be performed with (16.29) or (16.30). (b) Show that we can also perform this computation by solving the system (16.32). (c) Verify (16.33).

### 16.14

(a) Show that if $Z^{T} G Z$ is positive definite, then the denominator in (16.28a) is nonzero. (b) Show that if $Z^{T} r = r_{Z}\ne 0$ and $Z^{T} H Z$ is positive definite, then the denominator in (16.28e) is nonzero.

### 16.15

Consider problem (16.3), and assume that $A$ has full row rank and that $Z$ is a basis for the null space of $A$. Prove that there are no finite solutions if $Z^{T} G Z$ has negative eigenvalues.

### 16.16

(a) Assume that $A\ne 0.$ Show that the KKT matrix (16.7) is indefinite. (b) Prove that if the KKT matrix (16.7) is nonsingular, then $A$ must have full rank.

### 16.17

Consider the quadratic program

$$
\max 6x_{1} + 4x_{2} - 13 - x_{1}^{2} - x_{2}^{2},
$$

$$
\;\text{subject to}\; x_{1} + x_{2} \le 3, x_{1} \ge 0, x_{2} \ge 0. \tag{16.76}
$$

First solve it graphically, and then use your program implementing the active-set method given in Algorithm 16.3.

### 16.18

Using (16.39) and (16.41), explain briefly why the gradient of each blocking constraint cannot be a linear combination of the constraint gradients in the current working set $\mathcal{W}_{k}$.

### 16.19

Let $W$ be an $n \times n$ symmetric matrix, and suppose that $Z$ is of dimension $n \times t$. Suppose that $Z^T W Z$ is positive definite and that $\bar{Z}$ is obtained by removing a column from $Z$. Show that $\bar{Z}^T W \bar{Z}$ is positive definite.

### 16.20

Find a null-space basis matrix $Z$ for the equality-constrained problem defined by (16.74a), (16.74b).

### 16.21

Write down KKT conditions for the following convex quadratic program with mixed equality and inequality constraints:

$$
\min_x\ q(x) = \frac{1}{2}x^T G x + c^T x \quad \text{subject to}\quad Ax \ge b, \quad \bar{A}x = \bar{b},
$$

where $G$ is symmetric and positive semidefinite. Use these conditions to derive an analogue of the generic primal-dual step (16.58) for this problem.

### 16.22

Explain why for a bound-constrained problems the number of possible active sets is at most $3^{n}$.

### 16.23

(a) Show that the primal-dual system (16.58) can be solved using the augmented system (16.61) or the normal equations (16.62). Describe in detail how all the components $(\Delta x,\Delta y, \Delta\lambda)$ are computed. (b) Verify (16.65).

### 16.24

Program Algorithm 16.4 and use it to solve problem (16.76). Set all initial variables to be the vector $e = (1, 1,..., 1)^{T}$.

### 16.25

Let $\bar{x} \in \mathbb{R}^{n}$ be given, and let $x^{*}$ be the solution of the projection problem

$$
\min \|x -\bar{x}\|^{2} \;\text{subject to}\; l \le x \le u. \tag{16.77}
$$

For simplicity, assume that $-\infty < l_{i} < u_{i} < \infty$ for all $i = 1, 2,..., n$. Show that the solution of this problem coincides with the projection formula given by (16.69) that is, show that $x^{*} = P(\bar{x}, l, u)$. (Hint: Note that the problem is separable.)

### 16.26

Consider the bound-constrained quadratic problem (16.68) with

$$
G = \begin{bmatrix} 4 & 1 \\ 1 & 2 \end{bmatrix}, \quad c = \begin{bmatrix} -1 \\ 1 \end{bmatrix}, \quad l = \begin{bmatrix} 0 \\ 0 \end{bmatrix}, \quad \text{and } u = \begin{bmatrix} 5 \\ 3 \end{bmatrix}. \tag{16.78}
$$

Suppose $x^0 = (0, 2)^T$. Find $\bar{t}_1, \bar{t}_2, t_1, t_2, p^1, p^2$ and $x(t_1), x(t_2)$. Find the minimizer of $q(x(t))$.

### 16.27

Consider the search for the one dimensional minimizer of the function $q(x(t))$ defined by (16.73). There are 9 possible cases since $f, f', f''$ can each be positive, negative, or zero. For each case, determine the location of the minimizer. Verify that the rules described in Section 16.7 hold.

## 第 17 章　Penalty and Augmented Lagrangian Methods

### 17.1

(a) Write an equality-constrained problem which has a local solution and for which the quadratic penalty function $Q$ is unbounded for *any* value of the penalty parameter. (b) Write a problem with a single inequality constraint that has the same unboundedness property.

### 17.2

Draw the contour lines of the quadratic penalty function $Q$ for problem (17.5) corresponding to $\mu = 1.$ Find the stationary points of $Q$.

### 17.3

Minimize the quadratic penalty function for problem (17.3) for $\mu_{k} =$ $1, 10, 100, 1000$ using an unconstrained minimization algorithm. Set $\tau_{k} = 1/\mu_{k}$ in Framework 17.1, and choose the starting point $x_{k+1}^{s}$ for each minimization to be the solution for the previous value of the penalty parameter. Report the approximate solution of each penalty function.

### 17.4

For $z \in \mathbb{R}$, show that the function $\min (0, z)^{2}$ has a discontinuous second derivative at $z = 0.$ (It follows that quadratic penalty function (17.7) may not have continuous second derivatives even when $f$ and $c_{i}, i \in \mathcal{E} \cup \mathcal{I}$, in (17.6) are all twice continuously differentiable.)

### 17.5

Write a quadratic program similar to (17.31) for the case when the norm in (17.32) is the infinity norm.

### 17.6

Suppose that a nonlinear program has a minimizer $x^{*}$ with Lagrange multiplier vector $\lambda^{*}$. One can show ( Fletcher [101, Theorem 14.3.2]) that the function $\phi_{1}(x; \mu)$ does not have a local minimizer at $x^{*}$ unless $\mu > \|\lambda^{*}\|_{\infty}$. Verify that this observation holds for Example 17.1.

### 17.7

Verify (17.28).

### 17.8

Prove the second part of Theorem 17.4. That is, if $\hat{x}$ is a stationary point of $\phi_{1}(x; \mu)$ for all $\mu$ sufficiently large, but $\hat{x}$ is infeasible for problem (17.6), then $\hat{x}$ is an infeasible stationary point. (Hint: Use the fact that $D(\phi_{1}(\hat{x}; \mu); p) = \nabla f (\hat{x})^{T} p +$ $\mu D(h(\hat{x}); p)$, where $h$ is defined in (17.27).)

### 17.9

Verify that the KKT conditions for the bound-constrained problem

$$
\min_{x \in \mathbb{R}^n} \phi(x) \quad \text{subject to}\quad l \le x \le u
$$

are equivalent to the compactly stated condition

$$
x - P(x - \nabla\phi(x), l, u) = 0,
$$

where the projection operator $P$ onto the rectangular box $[l, u]$ is defined in (17.52).

### 17.10

Calculate the gradient and Hessian of the LCL objective functions $F_{k}(x)$ defined by (17.56) and (17.58). Evaluate these quantities at $x = x_{k}$.

### 17.11

Show that the function $\psi(t,\sigma; \mu)$ defined in (17.65) has a discontinuity in its second derivative with respect to $t$ when $t = \sigma/\mu$. Assuming that $c_{i}: \mathbb{R}^{n} \to \mathbb{R}$ is twice continuously differentiable, write down the second partial derivative matrix of $\psi(c_{i} (x),\lambda_{i}; \mu)$ with respect to $x$ for the two cases $c_{i} (x) <\lambda_{i} /\mu$ and $c_{i} (x) \ge a\lambda_{i} /\mu$.

### 17.12

Verify that the multipliers $\lambda_{i}, i \in \mathcal{I}$ defined in (17.63) are indeed those that attain the maximum in (17.62), and that the equality (17.64) holds. Hint: Use the fact that KKT conditions for the problem

$$
\max \phi(x) \;\text{subject to}\; x \ge 0
$$

indicate that at a stationary point, we either have $x_{i} = 0$ and $[\nabla \phi(x)]_{i} \le 0$, or $x_{i} > 0$ and $[\nabla \phi(x)]_{i} = 0.$

## 第 18 章　Sequential Quadratic Programming

### 18.1

Show that in the quadratic program (18.7) we can replace the linear term $\nabla f_{k}^{T} p$ by $\nabla_{x} \mathcal{L}(x_{k},\lambda_{k})^{T} p$ without changing the solution.

### 18.2

Prove Theorem 18.4.

### 18.3

Write a program that implements Algorithm 18.1. Use it to solve the problem

$$
\begin{aligned}
\min\quad & e^{x_1x_2x_3x_4x_5} - \frac{1}{2}\left(x_1^3 + x_2^3 + 1\right)^2 && (18.66)\\
\text{subject to}\quad & x_1^2 + x_2^2 + x_3^2 + x_4^2 + x_5^2 - 10 = 0, && (18.67)\\
& x_2x_3 - 5x_4x_5 = 0, && (18.68)\\
& x_1^3 + x_2^3 + 1 = 0. && (18.69)
\end{aligned}
$$

Use the starting point $x_0 = (-1.71, 1.59, 1.82, -0.763, -0.763)^T$. The solution is $x^* = (-1.8, 1.7, 1.9, -0.8, -0.8)^T$.

### 18.4

Show that the damped BFGS updating satisfies (18.17).

### 18.5

Consider the constraint $x_{1}^{2} + x_{2}^{2} = 1.$ Write the linearized constraints (18.7b) at the following points: $(0, 0)^{T}, (0, 1)^{T}, (0.1, 0.02)^{T}, -(0.1, 0.02)^{T}$.

### 18.6

Prove Theorem 18.2 for the case in which the merit function is given by $\phi(x; \mu) = f (x) + \mu\|c(x)\|_{q}$, where $q > 0.$ Use this lemma to show that the condition that ensures descent is given by $\mu > \|\lambda_{k+1}\|_{r}$, where $r > 0$ satisfies $r^{-1} + q^{-1} = 1.$

### 18.7

Write a program that implements the reduced-Hessian method given by (18.18), (18.19a), (18.21), (18.23). Use your program to solve the problem given in Exercise 18.3.

### 18.8

Show that the constraints (18.50b)–(18.50e) are always consistent.

### 18.9

Show that the feasibility problem (18.45a)–(18.45b) always has a solution $v_{k}$ lying in the range space of $A_{k}^{T}$. Hint: First show that if the trust-region constraint (18.45b) is active, $v_{k}$ lies in the range space of $A_{k}^{T}$. Next, show that if the trust region is inactive, the minimum-norm solution of (18.45a) lies in the range space of $A_{k}^{T}$.

## 第 19 章　Nonlinear Interior-Point Methods

### 19.1

Consider the nonlinear program

$$
\min f (x) \;\text{subject to}\; c_{E}(x) = 0, c_{I}(x) \ge 0. \tag{19.59}
$$

(a) Write down the KKT conditions of (19.1) and (19.59), and establish a one-to-one correspondence between KKT points of these problems (despite the different numbers of variables and multipliers). (b) The multipliers $z$ correspond to the *equality* constraints (19.1c) and should therefore be unsigned. Nonetheless, argue that (19.2) with $\mu = 0$ together with (19.3) can be seen as the KKT conditions of problem (19.1). Moreover, argue that the multipliers $z$ in (19.2) can be seen as the multipliers of the inequalities $c_{I}$ in (19.59). (c) Suppose $\bar{x}$ is feasible for (19.59). Show that LICQ holds at $\bar{x}$ for (19.59) if and only if LICQ holds at $(\bar{x}, \bar{s})$ for (19.1), with $\bar{s} = c_{I}(\bar{x})$. (d) Repeat part (c) assuming that the MFCQ condition holds (see Definition 12.6) instead of LICQ.

### 19.2

This question concerns Algorithm 19.1. (a) Extend the proof of Theorem 19.1 to the general nonlinear program (19.1). (b) Show that the theorem still holds if the condition $E(x_{k}, s_{k}, y_{k}, z_{k}) \le \mu_{k}$ is replaced by $E(x_{k}, s_{k}, y_{k}, z_{k}) \le \epsilon_{\mu_k}$, for any sequence $\epsilon_{\mu_k}$ that converges to 0 as $\mu_{k} \to 0.$ (c) Suppose that in Algorithm 19.1 the new iterate $(x_{k+1}, s_{k+1}, y_{k+1}, z_{k+1})$ is obtained by *any* means. What conditions are required on this iterate so that Theorem 19.1 holds?

### 19.3

Consider the nonlinear system of equations (11.1). Show that Newton's method (11.6) is invariant to scalings of the equations. More precisely, show that the Newton step $p$ does not change if each component of $r$ is multiplied by a nonzero constant.

### 19.4

Consider the system

$$
\begin{aligned}
x_1 + x_2 - 2 &= 0,\\
x_1x_2 - 2x_2^2 + 1 &= 0.
\end{aligned}
$$

Find all the solutions to this system. Show that if the first equation is multiplied by $x_2$, the solutions do not change but the Newton step taken from $(1, -1)$ will not be the same as that for the original system.

### 19.5

Let $(x, s, y, z)$ be a primal-dual solution that satisfies the LICQ and strict complementarity conditions. (a) Give conditions on $\nabla_{xx}^2 c_{\mathcal{L}}(x, s, y, z)$ that ensure that the primal-dual matrix in (19.6) is nonsingular. (b) Show that some diagonal elements of $\Sigma$ tend to infinity and others tend to zero when $\mu \to 0$. Can you characterize each case? Consider the cases in which $\Sigma$ is defined by (19.13) and (19.14). (c) Argue that the matrix in (19.6) is not ill conditioned under the assumptions of this problem.

### 19.6

(a) Introduce the change of variables $\tilde{p}_s = S^{-1} p_s$ in (19.12), and show that the $(2, 2)$ block of the primal-dual matrix has a cluster of eigenvalues around 0 when $\mu \to 0$. (b) Analyze the eigenvalue distribution of the $(2, 2)$ block if the change of variables is given by $\tilde{p}_s = \Sigma^{1/2} p_s$ or $\tilde{p}_s = \sqrt{\mu} S^{-1} p_s$. (c) Let $\gamma > 0$ be the smallest eigenvalue of $\nabla_{xx}^2 c_{\mathcal{L}}$. Describe a change of variables for which all the eigenvalues of the $(2, 2)$ block converge to $\gamma$ as $\mu \to 0$.

### 19.7

Program the simple interior-point method Algorithm 19.1 and apply it to the problem (18.69). Use the same starting point as in that problem. Try different values for the parameter $\sigma$.

### 19.8

(a) Compute the minimum-norm solution of the system of equations defined by (19.35). (This system defines the Newton component in the dogleg method used to find an approximate solution to (19.34).) Show that the computation of the Newton component can use the factorization of the augmented matrix defined in (19.36). (b) Compute the unconstrained minimizer of the quadratic in (19.34a) along the steepest descent direction, starting from $v = 0.$ (This minimizer defines the Cauchy component in the dogleg method used to find an approximate solution to (19.34).) (c) The dogleg step is a combination of the Newton and Cauchy steps from parts (a) and (b). Show that the dogleg step is in the range space of $\hat{A}^{T}$.

### 19.9

(a) If the normal subproblem (19.34a)–(19.34c) is solved by using the dogleg method, show that the solution $v$ is in the range space of matrix $\hat{A}^{T}$ defined in (19.36). (b) After the normal step $v$ is obtained, we define the residual vectors $r_{E}$ and $r_{I}$ as in (19.35) and $w =\tilde{p} - v$. Show that (19.33) becomes a quadratic program with circular trust-region constraint and bound constraint in the variables $w$. (c) Show that the solution $w$ of the problem derived in part (b) is orthogonal to the normal step $v$, that is, that $w^{T} v = 0.$

### 19.10

Verify that the least-squares multiplier formula (18.21) corresponding to (19.33a)–(19.33c) is given by (19.37).

### 19.11

(a) Write the primal-dual system (19.6) for problem (19.53), considering $s_{1}, s_{2}$ as slacks and denoting the multipliers of (19.53b), (19.53c) by $z_{1}, z_{2}$. (You should get a system of five equations with five unknowns.) Show that the matrix of the system is singular at any iterate of the form $(x, 0, 0)$. (b) Show that if the starting point in Example (19.53) lies in the region (19.54), the interior-point step leads to a point on the tangent line to the parabola, as illustrated in Figure 19.2. (More specifically, show that the tangent line never lies to the left of the parabola.) (c) Let $x^{(0)} = -2, s_{1}^{(0)} = 1, s_{2}^{(0)} = 1$, let $z_{1}^{(0)} = z_{2}^{(0)} = 1$, and let $\mu = 0.$ Compute the full Newton step based on the system in part (a). Truncate, if necessary, to satisfy a fraction to the boundary rule with $\tau = 1.$ Verify that the new iterate is still in the region (19.54). (d) Let us the consider the behavior of an SQP method. For the initial point in (c), show that the linearized constraints of problem (18.56) (don't forget the constraints $s_{1} \ge 0, s_{2} \ge 0)$ are inconsistent. Therefore, the SQP subproblem (18.11) is inconsistent, and a relaxation of the constraint of the SQP subproblem must be performed.

### 19.12

Consider the following problem in a single variable $x$:

$$
\min x \;\text{subject to}\; x \ge 0, 1 - x \ge 0.
$$

(a) Write the primal barrier function $P(x; \mu)$ associated with this problem. (b) Plot the barrier function for different values of $\mu$. (c) Characterize the minimizers of the barrier function as a function of $\mu$ and consider the limit as $\mu$ goes to 0.

### 19.13

Consider the scalar minimization problem

$$
\min_x \frac{1}{1 + x^2} \quad \text{subject to}\quad x \ge 1.
$$

Write down $P(x; \mu)$ for this problem, and show that $P(x; \mu)$ is unbounded below for any positive value of $\mu$. (See Powell [242] and M. Wright [313].)

### 19.14

The goal of this exercise is to describe an efficient implementation of the limited-memory BFGS version of the interior-point method using the compact representation (19.29). First we decompose the primal-dual matrix as

$$
\begin{bmatrix} \xi I & 0 & A_E^T & A_I^T \\ 0 & \Sigma & 0 & I \\ A_E & 0 & 0 & 0 \\ A_I & I & 0 & 0 \end{bmatrix} + \begin{bmatrix} W \\ 0 \\ 0 \\ 0 \end{bmatrix} \begin{bmatrix} MW^T & 0 & 0 & 0 \end{bmatrix}. \tag{19.60}
$$

Use the Sherman–Morrison–Woodbury formula to express the inverse (19.60). Then show that the primal-dual step (19.12) requires the solution of systems of the form $Cv = b$, where $C$ is the left matrix in (19.60) and $v$ and $b$ are certain vectors.
