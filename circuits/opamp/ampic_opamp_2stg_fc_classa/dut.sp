* Adapted from V. Saxena, AMPICBench, CC BY-NC 4.0. See docs/source-audit.md.
.subckt ampic_opamp_2stg_fc_classa ip im out bias vdd vss
${prefix}2 n0 n0 vss vss ${nmos} ${tail}
G3 n1 vss cur='v(bias,vss)*20u/vd'
G4 vdd n0 cur='v(bias,vss)*20u/vd'
${prefix}5 n1 n1 vdd vdd ${pmos} ${mir}
${prefix}6 n2 n2 n3 vss ${nmos} ${tail}
${prefix}7 n4 n4 n5 vss ${nmos} ${tail}
${prefix}8 n5 n5 vss vss ${nmos} ${tail}
${prefix}9 n6 n3 vss vss ${nmos} ${tail}
${prefix}10 n7 n3 vss vss ${nmos} ${tail}
${prefix}11 n8 n3 vss vss ${nmos} ${tail}
${prefix}12 n9 n5 n6 vss ${nmos} ${tail}
${prefix}13 n10 n5 n7 vss ${nmos} ${tail}
${prefix}14 n3 n5 n8 vss ${nmos} ${tail}
${prefix}15 n9 n10 n11 vdd ${pmos} ${mir}
${prefix}16 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}17 n4 n1 vdd vdd ${pmos} ${mir}
${prefix}18 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}19 n2 n1 vdd vdd ${pmos} ${mir}
${prefix}20 n12 n3 vss vss ${nmos} ${tail}
${prefix}21 n13 n5 n14 vss ${nmos} ${tail}
${prefix}22 n15 im n16 vss ${nmos} ${inp}
${prefix}23 n16 n5 n17 vss ${nmos} ${tail}
${prefix}24 n18 ip n16 vss ${nmos} ${inp}
${prefix}25 n17 n3 vss vss ${nmos} ${tail}
${prefix}26 n19 n3 vss vss ${nmos} ${tail}
${prefix}27 n14 n3 vss vss ${nmos} ${tail}
${prefix}28 n20 n5 n19 vss ${nmos} ${tail}
${prefix}29 n16 n5 n12 vss ${nmos} ${tail}
${prefix}30 n15 n20 vdd vdd ${pmos} ${mir}
${prefix}31 n15 n20 vdd vdd ${pmos} ${mir}
${prefix}32 n20 n10 n15 vdd ${pmos} ${mir}
${prefix}33 n13 n10 n18 vdd ${pmos} ${mir}
${prefix}34 n18 n20 vdd vdd ${pmos} ${mir}
${prefix}35 n18 n20 vdd vdd ${pmos} ${mir}
${prefix}36 out n5 n21 vss ${nmos} ${sink}
${prefix}37 n21 n3 vss vss ${nmos} ${tail}
${prefix}38 out n13 vdd vdd ${pmos} ${drive}
C39 n22 out 'ccpf*1p'
R40 n22 n13 3000
.ends ampic_opamp_2stg_fc_classa
