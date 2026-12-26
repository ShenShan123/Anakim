* AnalogGym PLL charge pump with matched control buffers
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_pump_buffer ip im a b out vdd vss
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
${prefix}17 n22 db out n21 ${pmos} ${inp}
${prefix}18 n22 dn n11 n21 ${pmos} ${inp}
${prefix}19 n11 up n21 n21 ${pmos} ${inp}
${prefix}20 out ub n21 n21 ${pmos} ${inp}
${prefix}21 out dn n22 vss ${nmos} ${inp}
${prefix}22 n21 up out vss ${nmos} ${inp}
${prefix}23 n11 db n22 vss ${nmos} ${inp}
${prefix}24 n21 ub n11 vss ${nmos} ${inp}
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
${prefix}h45_0 vss h45_6 up vss ${nmos} ${inp}
${prefix}h45_1 h45_6 ip vdd vdd ${pmos} ${mir}
${prefix}h45_2 h45_6 ip vss vss ${nmos} ${inp}
${prefix}h45_3 vdd h45_6 up vdd ${pmos} ${mir}
${prefix}h49_0 vss h49_6 dn vss ${nmos} ${inp}
${prefix}h49_1 h49_6 im vdd vdd ${pmos} ${mir}
${prefix}h49_2 h49_6 im vss vss ${nmos} ${inp}
${prefix}h49_3 vdd h49_6 dn vdd ${pmos} ${mir}
${prefix}h53_0 vss h53_6 ub vss ${nmos} ${inp}
${prefix}h53_1 h53_6 a vdd vdd ${pmos} ${mir}
${prefix}h53_2 h53_6 a vss vss ${nmos} ${inp}
${prefix}h53_3 vdd h53_6 ub vdd ${pmos} ${mir}
${prefix}h57_0 vss h57_6 db vss ${nmos} ${inp}
${prefix}h57_1 h57_6 b vdd vdd ${pmos} ${mir}
${prefix}h57_2 h57_6 b vss vss ${nmos} ${inp}
${prefix}h57_3 vdd h57_6 db vdd ${pmos} ${mir}
.ends git_pump_buffer
