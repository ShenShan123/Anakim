* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0802 ib1 vb1 vb2 vb3 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vss
${prefix}1 n14 vclk2 vss vss ${nmos} ${width}
${prefix}2 n14 vclk1 vss vss ${nmos} ${width}
${prefix}3 n13 vclk3 vss vss ${nmos} ${width}
${prefix}4 n17 vclk4 n13 vss ${nmos} ${width}
${prefix}5 vin2 vclk2 n16 vss ${nmos} ${width}
${prefix}6 n16 vclk1 vss vss ${nmos} ${width}
${prefix}7 n15 vclk2 vss vss ${nmos} ${width}
${prefix}8 n15 vclk1 vout1 vout1 ${nmos} ${width}
${prefix}9 vin1 vclk2 n20 vss ${nmos} ${width}
${prefix}10 n24 vout1 ib1 vss ${nmos} ${width}
${prefix}11 n18 n17 ib1 vss ${nmos} ${width}
${prefix}12 vout1 vb2 n22 vss ${nmos} ${width}
${prefix}13 n23 vb2 n19 vss ${nmos} ${width}
${prefix}14 n20 vclk1 vss vss ${nmos} ${width}
${prefix}15 n22 n23 vss vss ${nmos} ${width}
${prefix}16 n19 n23 vss vss ${nmos} ${width}
${prefix}17 n21 vclk4 vout1 vss ${nmos} ${width}
${prefix}18 n21 vclk3 vss vss ${nmos} ${width}
C19 vss n13 1p
C20 n14 n17 1p
C21 n17 n16 1p
C22 vout1 n15 1p
C23 vout1 n20 1p
C24 vout1 vout1 1p
C25 n21 vout1 1p
${prefix}26 n24 vb3 vdd vdd ${pmos} ${mir}
${prefix}27 n18 vb3 vdd vdd ${pmos} ${mir}
${prefix}28 vout1 vb1 n24 vdd ${pmos} ${mir}
${prefix}29 n23 vb1 n18 vdd ${pmos} ${mir}
.ends sky_at_0802
