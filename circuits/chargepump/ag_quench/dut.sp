* Adapted from AnalogGym, see docs/benchmarks.md for attribution and sizing changes.
.subckt ag_quench ip im a b out vdd vss
Gb5 vdd ib5 cur='5u*v(vdd,vss)/vd'
Gb10 vdd ib10 cur='10u*v(vdd,vss)/vd'
${prefix}1 n11 n11 n12 n12 ${pmos} ${mir}
${prefix}2 n13 out n12 n12 ${pmos} ${mir}
${prefix}3 n11 n14 vss vss ${nmos} ${tail}
${prefix}4 n13 n14 vss vss ${nmos} ${tail}
${prefix}5 vdd n15 vdd vdd ${pmos} ${mir}
${prefix}6 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n15 vdd vdd ${pmos} ${mir}
${prefix}8 vss n13 n14 n14 ${pmos} ${mir}
${prefix}9 ib5 vss vss vss ${nmos} ${tail}
${prefix}10 n16 vss vss vss ${nmos} ${tail}
${prefix}11 n17 vdd vdd vdd ${pmos} ${mir}
${prefix}12 n15 vdd vdd vdd ${pmos} ${mir}
${prefix}13 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}14 n19 n15 n20 vdd ${pmos} ${mir}
${prefix}15 n21 n17 n19 vdd ${pmos} ${mir}
${prefix}16 n15 n17 n18 vdd ${pmos} ${mir}
${prefix}17 n22 b out n21 ${pmos} ${inp}
${prefix}18 n22 im n11 n21 ${pmos} ${inp}
${prefix}19 n11 ip n21 n21 ${pmos} ${inp}
${prefix}20 out a n21 n21 ${pmos} ${inp}
${prefix}21 out im n22 vss ${nmos} ${inp}
${prefix}22 n21 ip out vss ${nmos} ${inp}
${prefix}23 n11 b n22 vss ${nmos} ${inp}
${prefix}24 n21 a n11 vss ${nmos} ${inp}
${prefix}25 n15 ib5 n23 vss ${nmos} ${tail}
${prefix}26 n22 ib5 n24 vss ${nmos} ${tail}
${prefix}27 n17 ib5 n25 vss ${nmos} ${tail}
${prefix}28 n26 ib5 n27 vss ${nmos} ${tail}
${prefix}29 n23 n16 vss vss ${nmos} ${tail}
${prefix}30 n24 n16 n28 vss ${nmos} ${tail}
${prefix}31 n25 n16 vss vss ${nmos} ${tail}
${prefix}32 n27 n26 vss vss ${nmos} ${tail}
${prefix}33 n16 ib10 n29 vss ${nmos} ${tail}
${prefix}34 n29 ib10 n26 vss ${nmos} ${tail}
${prefix}35 vss n16 vss vss ${nmos} ${tail}
${prefix}36 ib5 ib5 vss vss ${nmos} ${tail}
${prefix}37 ib10 ib10 n26 vss ${nmos} ${tail}
${prefix}38 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}39 vss ib5 vss vss ${nmos} ${tail}
${prefix}40 vdd n15 vdd vdd ${pmos} ${mir}
${prefix}41 vss vdd vss vss ${nmos} ${tail}
V42 n28 vss 0
V43 vdd n20 0
.ends ag_quench
