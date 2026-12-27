* Adapted from V. Saxena, AMPICBench, CC BY-NC 4.0. See docs/source-audit.md.
.subckt ampic_fc_amp ip im out bias vdd vss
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
${prefix}21 out n5 n13 vss ${nmos} ${sink}
${prefix}22 n14 ip n15 vss ${nmos} ${inp}
${prefix}23 n15 n5 n16 vss ${nmos} ${tail}
${prefix}24 n17 im n15 vss ${nmos} ${inp}
${prefix}25 n16 n3 vss vss ${nmos} ${tail}
${prefix}26 n18 n3 vss vss ${nmos} ${tail}
${prefix}27 n13 n3 vss vss ${nmos} ${tail}
${prefix}28 n19 n5 n18 vss ${nmos} ${tail}
${prefix}29 n15 n5 n12 vss ${nmos} ${tail}
${prefix}30 n14 n19 vdd vdd ${pmos} ${mir}
${prefix}31 n14 n19 vdd vdd ${pmos} ${mir}
${prefix}32 n19 n10 n14 vdd ${pmos} ${mir}
${prefix}33 out n10 n17 vdd ${pmos} ${drive}
${prefix}34 n17 n19 vdd vdd ${pmos} ${mir}
${prefix}35 n17 n19 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends ampic_fc_amp
