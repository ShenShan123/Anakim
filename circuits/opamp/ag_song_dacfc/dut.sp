* Adapted from AnalogGym, see docs/benchmarks.md for attribution and sizing changes.
.subckt ag_song_dacfc ip im out bias vdd vss
${prefix}1 n5 n6 vdd vdd ${pmos} ${mir}
${prefix}2 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n6 n8 n7 vdd ${pmos} ${mir}
${prefix}4 n9 n8 n5 vdd ${pmos} ${mir}
${prefix}5 n10 n8 n11 vdd ${pmos} ${mir}
${prefix}6 n9 n8 n12 vdd ${pmos} ${mir}
${prefix}7 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n15 ip n13 n13 ${pmos} ${inp}
${prefix}9 n16 im n13 n13 ${pmos} ${inp}
${prefix}10 out n10 vdd vdd ${pmos} ${drive}
${prefix}11 n15 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n16 n10 vdd vdd ${pmos} ${mir}
${prefix}13 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}14 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}15 n17 ip n18 n18 ${pmos} ${inp}
${prefix}16 n19 im n18 n18 ${pmos} ${inp}
${prefix}17 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}18 n20 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}20 n21 n14 vdd vdd ${pmos} ${mir}
${prefix}21 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}22 n9 n20 n22 vss ${nmos} ${tail}
${prefix}23 n6 n20 n23 vss ${nmos} ${tail}
${prefix}24 n23 n21 vss vss ${nmos} ${tail}
${prefix}25 n22 n21 vss vss ${nmos} ${tail}
${prefix}26 out n15 vss vss ${nmos} ${sink}
${prefix}27 n15 n16 vss vss ${nmos} ${tail}
${prefix}28 n16 n16 vss vss ${nmos} ${tail}
${prefix}29 n19 n21 vss vss ${nmos} ${tail}
${prefix}30 n9 n20 n19 vss ${nmos} ${tail}
${prefix}31 n17 n21 vss vss ${nmos} ${tail}
${prefix}32 n10 n20 n17 vss ${nmos} ${tail}
${prefix}33 n24 n21 vss vss ${nmos} ${tail}
${prefix}34 n20 n20 vss vss ${nmos} ${tail}
${prefix}35 n21 n20 n24 vss ${nmos} ${tail}
${prefix}36 n25 n21 vss vss ${nmos} ${tail}
${prefix}37 n8 n20 n25 vss ${nmos} ${tail}
G38 n14 vss cur='v(bias,vss)*10u/vd'
C39 n10 vss 'ccpf*1p'
C40 out n6 'ccpf*1p'
.ends ag_song_dacfc
