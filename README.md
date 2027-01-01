<body>
  <p>
      <br>
  </p>
  <div align="center">
    <br>
  </div>
  <div align="center"><img moz-do-not-send="true" src="Scheme+io_fichiers/Scheme+.png" title="by Damien MATTEI"
        alt="Scheme+" width="290" height="65"></div>
    <h2 style="text-align: center;"><span style="color: #00cccc;"><i>Enhancing
          Scheme (and Lisp-like) language. </i></span></h2>
    <h2 style=" text-align: center;">Damien Mattei<br>
    </h2>
    <p style="text-align: center;"><i><br>
      </i></p>
    <p style="text-align: center;"><i>"Doubts are such tiny things. A mind with
        no room for doubts must have no room for thoughts either."</i> -<a href="https://www.ics.uci.edu/%7Epattis/"
        target="_blank">R. Patti</a></p>
    <p style="text-align: center;"><br>
    </p>
    <h1 style="text-align: center;"><b><span style="color: #000099;">Scheme+</span></b><b><span
          style="color: #999999;"> <font size="+2">version 24.0 for TR7<br>
          </font></span></b></h1>
    <p><br>
    </p>
    <p><b>Documentation:</b> the API of Scheme+ for TR7 is almost identical to the one of Scheme+ for Racket , see the
    <a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html" target="_blank">documentation of Scheme+ for Racket</a>.
    The differences are listed below (mainly : &lt;- and := only assign , a variable is defined with &lt;+ , the programs
    are converted by a parser before TR7 runs them , and they import themselves the libraries of R7RS that they use).</p>
    <p><b>Other versions:</b> Scheme+ for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket" target="_blank">Racket</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Guile" target="_blank">Guile</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kawa" target="_blank">Kawa</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chicken" target="_blank">CHICKEN</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chez" target="_blank">Chez Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gambit" target="_blank">Gambit</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-MIT" target="_blank">MIT Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Loko" target="_blank">Loko Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gauche" target="_blank">Gauche</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Larceny" target="_blank">Larceny</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-s7" target="_blank">s7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gerbil" target="_blank">Gerbil</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Cyclone" target="_blank">Cyclone</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Sagittarius" target="_blank">Sagittarius</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chibi" target="_blank">Chibi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Skint" target="_blank">Skint</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-IronScheme" target="_blank">IronScheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Mosh" target="_blank">Mosh</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kaappi" target="_blank">Kaappi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Ypsilon" target="_blank">Ypsilon</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Scheme48" target="_blank">Scheme48</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Foment" target="_blank">Foment</a> and for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Picrin" target="_blank">Picrin</a>.</p>

<h2><u>Version 24.0:</u></h2>
<p>The first version of Scheme+ for <a href="https://gitlab.com/jobol/tr7" target="_blank">TR7</a> , the small interpreter of R7RS written in C ,
with the changes prepared for the version 24.0 of the other versions (their last release is the 23) : the libraries of Scheme+ and
the parser are translated from the Kaappi version , with the same features : infix with operator precedence (Pratt parser) , chained comparisons that evaluate a middle
operand once ({0 &lt; f(x) &lt;= 3}) , superscripts , postfix , square brackets and slices , def with return , overloading , the
pragmas CARE-OF-QUOTES-ON / CARE-OF-QUOTES-OFF , the declaration <code>(declare-literal op ...)</code> , the type annotation
(ANNOTATION-ON) and the loops for , while and do ... while translated with it into loops with arguments (the pragmas LOOPS-OFF /
LOOPS-ON). The programs can also be written with the sweet-expressions (SRFI 110).</p>
<p>The parser contains an expander of R7RS , with hygienic macros (expander/) : <b>the converted program is plain TR7 code</b> ,
where all the macros of Scheme+ and of the program are expanded and the libraries written with the program. A program is written
in R7RS , as for the other versions of Scheme+.</p>

<h3>Requirements and build</h3>
<p><b>TR7 2.0.20</b> (developed and tested with this version , on x86-64 under <b>Linux</b>) and nothing else. It is built from its
sources with one change
(<a href="https://gitlab.com/jobol/tr7/-/archive/v2.0.20/tr7-v2.0.20.tar.gz" target="_blank">tr7-v2.0.20.tar.gz</a> , &lt;dir&gt; is the
directory of Scheme+ for TR7) :</p>
<pre>
tar xzf tr7-v2.0.20.tar.gz
cd tr7-v2.0.20
patch -p1 &lt; &lt;dir&gt;/tools/tr7-gc.patch
make clean
make tr7i
</pre>
<p id="patch"><b><a href="tools/tr7-gc.patch">tools/tr7-gc.patch</a></b> : TR7 2.0.20 cleans its memory only when it is full , after 1.2 GB , and
at this moment it can lose values that the program still uses. A program that runs for a long time then stops with an error that has no
reason , or <b>gives a wrong result without a message</b> , without Scheme+ too. This program in Scheme displays 14999595.0 , the right result is
50000000.0 :</p>
<pre>
(define (f n) (let loop ((i 0) (s 0.)) (if (= i n) s (loop (+ i 1) (+ s 0.5)))))
(display (f 100000000))
</pre>
<p>The patch keeps these values , and adds the zero that was missing at the end of the texts made by <code>string</code> and
<code>vector-&gt;string</code> (string-&gt;number could read one digit too many). With it , the tests of TR7 pass as before , and those of
Scheme+ give the same results with a memory that starts at 8 MB , cleaned very often , as with 1.2 GB. Without it , the short programs run (less
than 1.2 GB used in all) , not the benchmarks.</p>
<p>Then , in the directory of Scheme+ for TR7 :</p>
<pre>
make TR7=/path/to/tr7i
</pre>
<p>expands the 75 libraries of Scheme+ in lib/ , in about 6 seconds : a program starts in less than 0.1 s , a conversion takes 0.3 s for
a small program. When tr7i is in the PATH , <code>make</code> alone is enough ; the path is kept in the file .tr7 , used by the
parsers , the tests and the examples. TR7 finds its own libraries (tr7libs) where it was built or installed ; if it was moved , give
their directory in the environment variable TR7_LIB_PATH. <code>make clean</code> removes what make has written.</p>
<p>TR7 takes its memory by blocks of 1.2 GB , a size chosen when it is built. <code>make tr7i CFLAGS="-O3 -DITEM_SEGSIZE=32000000"</code> gives a
TR7 that uses 260 MB , at the same speed.</p>

<h3>Converting and running a program</h3>
<p><b>The programs are converted by the parser curly-infix2prefix4tr7</b> :</p>
<pre>
&lt;dir&gt;/curly-infix2prefix4tr7 program+.scm &gt; program.scm
&lt;dir&gt;/tr7+ program.scm arguments ...
</pre>
<p><b>tr7+</b> is a script that runs TR7 on the converted program , with its arguments (command-line of R7RS) ; <code>tr7i -1
program.scm arguments ...</code> does the same. The converted program loads lib/scheme+.scm (the runtime of Scheme+) in the
directory of Scheme+ for TR7 , or in the one given by the environment variable SCHEME_PLUS_TR7.</p>
<p>The options of the parser : <b>--verbose</b> , <b>--help</b> , <b>-I directory</b> (the libraries of the program) ,
<b>--prefix</b> (the program in prefix Scheme with the macros not expanded , to read it). The comments are not copied into the
converted file. The parser gives , before the expansion of the macros , the same code as the parser of Racket
(curly-infix2prefix4racket.rkt) , checked on 83 conversions , with and without the type annotation : 74 are the same , the 9 others
contain fractions or complex numbers , that TR7 does not have.</p>
<p>Example :</p>
<pre>
(import (scheme base) (scheme write) (Scheme+))

(def (g n)
  (when {n &gt; 2} (return 'big))
  'small)

{v &lt;+ (vector 1 2 3)}
{v[0] &lt;- 9}
(display (list {3 * 2 + 1} (g 5) v {v[1 :]} {2 ** 10}))
</pre>
<p>displays <code>(7 big #(9 2 3) #(2 3) 1024)</code>.</p>
<p><b>A program imports itself the libraries of R7RS that it uses</b> : <code>(scheme base)</code> , <code>(scheme
write)</code> for display , <code>(scheme inexact)</code> for sqrt , exp , sin ... , <code>(scheme cxr)</code> for caddr ,
<code>(scheme char)</code> , <code>(scheme read)</code> , <code>(scheme case-lambda)</code> ... All the imports are at the
beginning of the program. The other procedures of TR7 are in the library <code>(tr7 base)</code> , always with only :
<code>(import (only (tr7 base) string-pad iota))</code>. <code>(srfi 1)</code> (lists) and <code>(srfi 69)</code> (hash tables) can be
imported ; the other libraries given with TR7 can not be imported by a program of Scheme+.</p>
<p><b>A library of the program</b> (define-library) is converted as a program , in a file lib/NAME.sld for example (a library
(my lib) in lib/my/lib.sld) ; the parser finds it with <b>-I lib</b> and writes it in the converted program , that is then a
single file. The <a href="examples/Makefile">Makefile of the examples</a> does it for the library of matrices of the neural
network.</p>

<h3 id="type-annotation">The type annotation</h3>
<p>In a region ANNOTATION-ON , with the forms <code>(type flonum? x)</code> , <code>(type fixnum? i)</code> ... , the
annotation of Scheme+ (the same as in Racket) specializes the operations : {x * y} of two flonums , {i + 1} of a fixnum ,
v[i] of a vector ... In the converted program <b>they are the generic operations of TR7</b> (+ , * , sqrt ... , that a program
that overloads + does not change) and vector-ref , vector-set! ... : the gain is that nothing looks for the type of the
operands (overloading , square brackets) at the execution. As in Guile and Gauche , <b>they do not check the types</b> : an
exact 3 given for a flonum gives the result of the generic operation , not an error. For example :</p>
<pre>
(define (horner x)
  (type flonum? x)
  {1.0 + x * {2.0 + x * 3.0}})
</pre>
<p>is converted into :</p>
<pre>
(define (horner x) (+ 1.0 (* x (+ 2.0 (* x 3.0)))))
</pre>
<p>In a region ANNOTATION-ON the parser translates also the loops for , while and do ... while of Scheme+ , whose
variables are modified by an assignment at each turn , into loops with arguments , as the do of R7RS (SRFI-105/loops) :</p>
<pre>
{sum &lt;+ 0.0}
(for ({k &lt;+ 0} {k &lt; n} {k := k + 1})
  {sum := sum + v[k]})
</pre>
<p>The variables modified in an if , a when or an inner loop , or used by a lambda , stay assigned ; a loop with break or
continue is not translated. Limit , as with the do of R7RS : a procedure called in the loop that keeps its continuation
(call/cc) and goes back to it several times finds the variables as they were at the call. The pragma <b>LOOPS-OFF</b>
stops this translation , by region as ANNOTATION-OFF , <b>LOOPS-ON</b> starts it again : see
<a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html#%28part._loops-annotation%29" target="_blank">the manual</a>.</p>
<p>The benchmarks of Scheme+ (<a href="examples/benchmarks">examples/benchmarks</a> , translated from Scheme+ for Racket ,
<b>examples/benchmarks/run-benchmarks.sh</b>) give the same results in all their versions. With the annotation a program of Scheme+
in infix runs at the speed of the same program written in Scheme. Without it , the square brackets , that find the type of the
container at each access , make the product of matrices in infix about 2 times slower. Twelve other programs , most of them from
the R7RS benchmarks of Larceny , are in <a href="examples/benchmarks/r7rs/README.md">examples/benchmarks/r7rs</a> , in Scheme and in
Scheme+ with the annotation (<b>run-r7rs.sh</b>). They need the TR7 with <a href="#patch">the patch</a>.</p>
<h3 id="sweet-expressions">Sweet-expressions (SRFI 110)</h3>
<p>A program can be written with the indentation instead of the parenthesis , as with
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket/tree/main/SRFI-110" target="_blank">SRFI 110 for Racket</a> (its reader is
translated for TR7 : SRFI-110/kernel.sld) , with the curly infix and all of Scheme+ , the type annotation included.
It is converted by the parser sweet-infix2prefix4tr7 , with the same options (--verbose , --help) :</p>
<pre>
&lt;dir&gt;/sweet-infix2prefix4tr7 program-sweet+.scm &gt; program.scm
</pre>
<p>Example :</p>
<pre>
import (scheme base) (scheme write) (Scheme+)

define (fib n)
  if {n &lt; 2}
    n
    {fib{n - 1} + fib{n - 2}}

display fib(25)
</pre>
<p>is <code>(define (fib n) (if (&lt; n 2) n (+ (fib (- n 1)) (fib (- n 2))))) (display (fib 25))</code> , after the import.
An empty line ends an expression. As specified by SRFI 110 , a directive written alone at the beginning of a line changes
the reading from the next datum : <code>#!curly-infix</code> reads the rest of the file with the rules of SRFI 105 ,
<code>#!sweet</code> goes back to the sweet-expressions , <code>#!no-sweet</code> reads with the reader of R7RS. The
parser gives the same code as the one of SRFI 110 for Racket , checked on 16 conversions (one differs : a complex number).
The Makefile of examples/ converts the files named *-sweet+.scm with this parser , the other ones with
curly-infix2prefix4tr7.</p>

<h3>Differences with Scheme+ for Racket</h3>
<ul>
<li><b>&lt;- and := only assign</b> (set!) , they never define a variable : a variable is defined with <b>&lt;+</b> (or
define , declare). In Racket := and &lt;- define a name not yet bound. The parser writes a warning on stderr for an
assignment to a name defined nowhere in the program , and for a name used and not defined.</li>
<li>The procedures known by the infix parser (a procedure is not an operand) are those of R7RS and of (Scheme+).</li>
<li>The overloaded operator gets its original from the value of its name imported by the program , or from a library given
by its name : <code>(overload-operator * (scheme base) multiply-matrix-matrix (matrix? matrix?))</code>. A library that
overloads an operator excludes it from its imports and exports it , and the programs that use it exclude it from their
other imports (see <a href="examples/matrix-by-vectors%2B.scm">examples/matrix-by-vectors+.scm</a> and the neural
network). A procedure defined before the overload keeps the original operator.</li>
<li><b>There are no keyword arguments</b> : the optional parameters are those of R7RS , a rest parameter (<code>(define (f
a . r) ...)</code>) or case-lambda.</li>
<li>The records are those of R7RS (define-record-type) ; the arrays of SRFI 25 (make-array , shape , array-ref ...) , that
the square brackets read , are given by (Scheme+). The format of Racket and Guile (~a ~s ~% ...) is in
<code>(import (only (Scheme+ tr7-names) format))</code>.</li>
<li>No source locations (the converted file is a new file).</li>
</ul>

<h3 id="rules">Rules of TR7</h3>
<ul>
<li><b>The exact integers have 62 bits</b> (up to 2305843009213693951) : a greater result is a flonum , <code>{2 ** 60}</code> is exact
and <code>{2 ** 70}</code> is 1.180591620717411e+21. A greater integer written in a program is refused by the parser , with a message.</li>
<li><b>There are no fractions and no complex numbers</b> : <code>{10 / 2}</code> is 5.0 (accepted as an index : <code>v[10 / 2]</code>) , <code>(sqrt
16)</code> is 4.0 , <code>(sqrt -4.0)</code> is +nan.0 , <code>(sin 0)</code> is 0.0 , <code>(exp 0)</code> is 1.0. A division by zero is an error , with
flonums too.</li>
<li><b>The flonums are displayed with 16 digits</b> : <code>{0.1 + 0.2}</code> is displayed 0.3 but keeps its value ; the constants of a program
keep all their digits.</li>
<li><b>The characters are those of Unicode</b> , in the strings and in the names (<code>x₁</code> , <code>ηₛ</code> , <code>·</code>) ;
in the converted program some names are between bars (<code>|·|</code>) , and display writes these symbols with their bars.</li>
<li><b>The arguments of a procedure are computed from right to left.</b></li>
<li><b>A literal vector can not be modified</b> (<code>#(1 2 3)</code> , "can not set immutable") : use <code>(vector 1 2 3)</code>.</li>
<li><b>A recursion that is not terminal has a limited depth</b> : 200000 calls pass , 250000 give a stack overflow , with one line
of message for each call. A loop (for , while , a named let) has no limit.</li>
<li><b>A variable defined nowhere</b> : the parser writes a warning , and TR7 gives an error when the program uses it.</li>
<li><b>When an error happens , TR7 writes the message on stderr , with the line of the converted program , and the program stops</b> ;
the exit code is 1.</li>
<li><b>A macro of the program</b> is written with syntax-rules , or with syntax-case (the one of Scheme+) :
<pre>
(import (scheme base) (scheme write) (Scheme+) (Scheme+ syntax-case))

(define-syntax add2
  (syntax-case-transformer
    (lambda (stx) (syntax-case stx () ((_ a b) #'(+ a b))))))
</pre>
or with er-macro-transformer (<code>(import (only (tr7 base) er-macro-transformer))</code>).</li>
</ul>

<h3>Tests</h3>
<p><b>make test</b> runs the tests of Scheme+ for Kaappi translated for TR7 (<b>tests/run-tests.sh</b>) : 839 checks , 826 pass ,
the 13 others are known differences of TR7 (tests/tr7-differences.scm : a division , sqrt , sin and exp give a flonum , set! of a name
defined nowhere defines it) ; the checks of the annotation with a library
(tests/annotation.sh) and of the place of the errors of reading (tests/errors.sh) ; then the test suite of the sweet-expression
reader of the <a href="https://sourceforge.net/p/readable/code" target="_blank">Readable project</a> (tests/sweet-testsuite.sh ,
456 tests : 454 pass in the strict SRFI 105 mode , the 2 others are complex numbers ; in the mode of Scheme+ 447 pass , 7 others are the
curly brackets read as infix with precedence , as in the other versions). The checks of rackunit are counted by the library (tests rackunit) of
tests/rackunit.sld , each failed check is displayed with its expected and actual values.</p>

<h3>Examples</h3>
<p>In <a href="examples">examples/</a> , converted by <b>make</b> (the <a href="examples/Makefile">Makefile</a>) , or by
<b>make examples</b> in the directory of Scheme+ for TR7 : the converted files and the converted library are in
output_files_directory/.</p>
<ul>
<li><a href="examples/SssDyna%2B.scm">SssDyna+.scm</a> : the subset sum problem by dynamic programming (an array of
SRFI 25) , <b>make sssdyna</b>.</li>
<li><a href="examples/example-sweet%2B.scm">example-sweet+.scm</a> : a small program written with the sweet-expressions
(SRFI 110) and the type annotation (the sieve of Eratosthenes , Fibonacci , a product of matrices , Newton ...) ,
<b>make sweet</b>.</li>
<li><a href="examples/backpropagation_Nhidden_layers_matrix_v3_by_vectors4tr7%2B.scm">backpropagation_Nhidden_layers_matrix_v3_by_vectors4tr7+.scm</a>
: the neural network with N hidden layers and its back propagation , translated from Scheme+ for Racket , with the library
<a href="examples/matrix-by-vectors%2B.scm">(matrix-by-vectors)</a> (* and · overloaded for the matrices , the square
brackets of the matrices overloaded in the library and used by the program) and the type annotation : the network is a
record built by a procedure with named arguments (<code>(make-BackPropagationNetwork 'nc #(1 2 1) 'nbiter 5000
...)</code>) , its methods are procedures , with a fixed seed : the results are the same at each run.
<b>make retro</b> (some minutes , with the TR7 that has <a href="#patch">the patch</a>).</li>
<li><a href="examples/benchmarks">benchmarks/</a> : the benchmarks of Scheme+ , <b>./run-benchmarks.sh</b> (see
<a href="#type-annotation">The type annotation</a>).</li>
</ul>
  </body>
