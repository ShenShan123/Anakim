* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1154 vcont1 vcont2 vcont3 vcont4 vdd vout1 vout2 vss
${prefix}1 vout1 n16 vdd vdd ${pmos} ${mir}
${prefix}2 vout2 n21 vdd vdd ${pmos} ${mir}
${prefix}3 vout2 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n20 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n17 vdd vdd ${pmos} ${mir}
${prefix}6 n19 n8 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n18 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n9 vout1 vdd vdd ${pmos} ${mir}
${prefix}10 n16 n15 vdd vdd ${pmos} ${mir}
${prefix}11 n16 vout2 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n14 vdd vdd ${pmos} ${mir}
${prefix}13 n13 n12 vdd vdd ${pmos} ${mir}
${prefix}14 n13 n19 vdd vdd ${pmos} ${mir}
${prefix}15 n8 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vout2 n19 vss vss ${nmos} ${width}
${prefix}18 vout1 n10 vss vss ${nmos} ${width}
${prefix}19 n20 vcont4 vout2 vss ${nmos} ${width}
${prefix}20 n21 vcont4 vout1 vss ${nmos} ${width}
${prefix}21 n18 vcont3 n10 vss ${nmos} ${width}
${prefix}22 n17 vcont3 n19 vss ${nmos} ${width}
${prefix}23 n10 n9 vss vss ${nmos} ${width}
${prefix}24 n19 n16 vss vss ${nmos} ${width}
${prefix}25 n16 n13 vss vss ${nmos} ${width}
${prefix}26 n9 n8 vss vss ${nmos} ${width}
${prefix}27 n14 vcont2 n16 vss ${nmos} ${width}
${prefix}28 n15 vcont2 n9 vss ${nmos} ${width}
${prefix}29 n13 vout1 vss vss ${nmos} ${width}
${prefix}30 n8 vout2 vss vss ${nmos} ${width}
${prefix}31 n11 vcont1 n13 vss ${nmos} ${width}
${prefix}32 n12 vcont1 n8 vss ${nmos} ${width}
.ends sky_at_1154
