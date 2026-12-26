* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0761 ib1 ib2 vb1 vb2 vb3 vb4 vb5 vb6 vclk1 vclk2 vclk3 vclk4 vclk5 vdd vin1 vout1 vss
${prefix}1 n29 vb6 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 vb5 n22 vdd ${pmos} ${mir}
${prefix}3 n17 vb5 n29 vdd ${pmos} ${mir}
${prefix}4 n22 vb6 vdd vdd ${pmos} ${mir}
${prefix}5 n20 vb2 n19 vdd ${pmos} ${mir}
${prefix}6 n18 vb2 n27 vdd ${pmos} ${mir}
${prefix}7 n19 vb3 vdd vdd ${pmos} ${mir}
${prefix}8 n27 vb3 vdd vdd ${pmos} ${mir}
${prefix}9 vdd n24 n23 vss ${nmos} ${width}
${prefix}10 n23 vclk2 n26 vss ${nmos} ${width}
${prefix}11 n23 vclk5 n26 vss ${nmos} ${width}
${prefix}12 n20 vclk2 n28 vss ${nmos} ${width}
${prefix}13 n24 vclk4 n20 vss ${nmos} ${width}
${prefix}14 vout1 vclk3 n21 vss ${nmos} ${width}
${prefix}15 n25 vclk2 vss vss ${nmos} ${width}
${prefix}16 n21 vclk1 vin1 vss ${nmos} ${width}
${prefix}17 n22 n24 ib2 vss ${nmos} ${width}
${prefix}18 n29 vss ib2 vss ${nmos} ${width}
${prefix}19 n30 n17 vss vss ${nmos} ${width}
${prefix}20 n31 n17 vss vss ${nmos} ${width}
${prefix}21 vout1 vb4 n30 vss ${nmos} ${width}
${prefix}22 n17 vb4 n31 vss ${nmos} ${width}
${prefix}23 n19 n28 ib1 vss ${nmos} ${width}
${prefix}24 n27 n25 ib1 vss ${nmos} ${width}
${prefix}25 n32 n18 vss vss ${nmos} ${width}
${prefix}26 n33 n18 vss vss ${nmos} ${width}
${prefix}27 n20 vb1 n32 vss ${nmos} ${width}
${prefix}28 n18 vb1 n33 vss ${nmos} ${width}
C29 n26 n24 1p
C30 vout1 n24 1p
C31 n28 vss 1p
C32 n25 n21 1p
R33 n23 vss 10k
.ends sky_at_0761
