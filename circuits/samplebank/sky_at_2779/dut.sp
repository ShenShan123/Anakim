* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2779 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n17 n11 n12 n15 ${pmos} ${mir}
${prefix}4 n13 vss n12 n15 ${pmos} ${mir}
${prefix}5 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n17 vss vss ${nmos} ${width}
${prefix}7 n14 n13 vss vss ${nmos} ${width}
${prefix}8 n17 n17 vss vss ${nmos} ${width}
${prefix}9 n13 n13 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n8 n16 vss vss ${nmos} ${width}
${prefix}12 n16 n16 vss vss ${nmos} ${width}
${prefix}13 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}15 n16 n9 vdd vdd ${pmos} ${mir}
R16 vb2 vss 10k
${prefix}17 n9 n11 vb2 vss ${nmos} ${width}
${prefix}18 n11 vb2 vss vss ${nmos} ${width}
${prefix}19 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}20 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}22 n10 vclk2 n11 vss ${nmos} ${width}
C23 n11 vout1 1p
C24 n10 vss 1p
.ends sky_at_2779
