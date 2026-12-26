* Adapted from AnalogGym, see docs/benchmarks.md for attribution and sizing changes.
.subckt ag_qu2017_azc ip im out bias vdd vss
${prefix}1 n5 n6 vdd vdd ${pmos} ${mir}
${prefix}2 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}4 out n9 vdd vdd ${pmos} ${drive}
${prefix}5 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n9 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n13 ip n14 n14 ${pmos} ${inp}
${prefix}10 n15 im n14 n14 ${pmos} ${inp}
${prefix}11 n14 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n16 n8 vdd vdd ${pmos} ${mir}
${prefix}13 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n5 vss vss ${nmos} ${tail}
${prefix}15 n6 n11 vss vss ${nmos} ${tail}
${prefix}16 n17 n15 vss vss ${nmos} ${tail}
${prefix}17 n18 n13 vss vss ${nmos} ${tail}
${prefix}18 out n10 vss vss ${nmos} ${sink}
${prefix}19 n11 n19 vss vss ${nmos} ${tail}
${prefix}20 n5 n20 vss vss ${nmos} ${tail}
${prefix}21 n15 n16 vss vss ${nmos} ${tail}
${prefix}22 n12 n17 n15 vss ${nmos} ${tail}
${prefix}23 n13 n16 vss vss ${nmos} ${tail}
${prefix}24 n9 n18 n13 vss ${nmos} ${tail}
${prefix}25 n16 n16 vss vss ${nmos} ${tail}
G26 n8 vss cur='v(bias,vss)*10u/vd'
C27 n20 vss 'ccpf*1p'
C28 n19 vss 'ccpf*1p'
C29 n13 out 'ccpf*1p'
R30 n5 n20 10k
R31 n5 n19 10k
R32 n7 n18 10k
R33 n7 n17 10k
.ends ag_qu2017_azc
