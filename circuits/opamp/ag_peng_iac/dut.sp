* Adapted from AnalogGym, see docs/benchmarks.md for attribution and sizing changes.
.subckt ag_peng_iac ip im out bias vdd vss
${prefix}1 n5 n6 n7 vdd ${pmos} ${mir}
${prefix}2 out n8 vdd vdd ${pmos} ${drive}
${prefix}3 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}4 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n6 n11 vdd ${pmos} ${mir}
${prefix}6 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n13 ip n14 n14 ${pmos} ${inp}
${prefix}10 n15 im n14 n14 ${pmos} ${inp}
${prefix}11 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n16 n6 n17 vdd ${pmos} ${mir}
${prefix}13 n17 n9 vdd vdd ${pmos} ${mir}
${prefix}14 n18 n6 n19 vdd ${pmos} ${mir}
${prefix}15 n19 n9 vdd vdd ${pmos} ${mir}
${prefix}16 n20 n6 n21 vdd ${pmos} ${mir}
${prefix}17 n21 n9 vdd vdd ${pmos} ${mir}
${prefix}18 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}19 out n5 vss vss ${nmos} ${sink}
${prefix}20 n22 n10 vss vss ${nmos} ${tail}
${prefix}21 n5 n10 vss vss ${nmos} ${tail}
${prefix}22 n15 n20 vss vss ${nmos} ${tail}
${prefix}23 n12 n16 n15 vss ${nmos} ${tail}
${prefix}24 n13 n20 vss vss ${nmos} ${tail}
${prefix}25 n8 n16 n13 vss ${nmos} ${tail}
${prefix}26 n23 n20 vss vss ${nmos} ${tail}
${prefix}27 n10 n16 n22 vss ${nmos} ${tail}
${prefix}28 n16 n16 vss vss ${nmos} ${tail}
${prefix}29 n20 n16 n23 vss ${nmos} ${tail}
${prefix}30 n24 n20 vss vss ${nmos} ${tail}
${prefix}31 n18 n16 n24 vss ${nmos} ${tail}
${prefix}32 n25 n20 vss vss ${nmos} ${tail}
${prefix}33 n6 n16 n25 vss ${nmos} ${tail}
${prefix}34 n22 n20 vss vss ${nmos} ${tail}
G35 n9 vss cur='v(bias,vss)*10u/vd'
C36 n5 n26 'ccpf*1p'
C37 n8 out 'ccpf*1p'
R38 n26 vss 10k
.ends ag_peng_iac
