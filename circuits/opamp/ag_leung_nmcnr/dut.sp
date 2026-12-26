* Adapted from AnalogGym, see docs/benchmarks.md for attribution and sizing changes.
.subckt ag_leung_nmcnr ip im out bias vdd vss
${prefix}1 out n5 vdd vdd ${pmos} ${drive}
${prefix}2 n6 n5 vdd vdd ${pmos} ${mir}
${prefix}3 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n10 ip n11 n11 ${pmos} ${inp}
${prefix}7 n12 im n11 n11 ${pmos} ${inp}
${prefix}8 n11 n5 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n5 vdd vdd ${pmos} ${mir}
${prefix}10 n14 n5 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n5 vdd vdd ${pmos} ${mir}
${prefix}12 n5 n5 vdd vdd ${pmos} ${mir}
${prefix}13 out n6 vss vss ${nmos} ${sink}
${prefix}14 n6 n7 vss vss ${nmos} ${tail}
${prefix}15 n7 n7 vss vss ${nmos} ${tail}
${prefix}16 n12 n15 vss vss ${nmos} ${tail}
${prefix}17 n9 n13 n12 vss ${nmos} ${tail}
${prefix}18 n10 n15 vss vss ${nmos} ${tail}
${prefix}19 n8 n13 n10 vss ${nmos} ${tail}
${prefix}20 n16 n15 vss vss ${nmos} ${tail}
${prefix}21 n13 n13 vss vss ${nmos} ${tail}
${prefix}22 n15 n13 n16 vss ${nmos} ${tail}
${prefix}23 n17 n15 vss vss ${nmos} ${tail}
${prefix}24 n14 n13 n17 vss ${nmos} ${tail}
G25 n5 vss cur='v(bias,vss)*10u/vd'
C26 n18 n6 'ccpf*1p'
C27 n8 n18 'ccpf*1p'
R28 n18 out 10k
.ends ag_leung_nmcnr
