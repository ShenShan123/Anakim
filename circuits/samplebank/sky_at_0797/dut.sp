* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0797 ib1 ib2 vb1 vb2 vb3 vb4 vb5 vb6 vclk1 vclk2 vcont1 vdd vin1 vout1 vss
C1 vout1 n17 1p
C2 n17 vin1 1p
C3 n23 n21 1p
C4 n22 n20 1p
C5 n16 n15 1p
C6 vcont1 n17 1p
C7 vout1 n24 1p
C8 n24 vin1 1p
${prefix}9 n23 vclk2 vout1 vss ${nmos} ${width}
${prefix}10 n17 vclk1 n21 vss ${nmos} ${width}
${prefix}11 n22 vclk2 n24 vss ${nmos} ${width}
${prefix}12 vcont1 vclk1 n20 vss ${nmos} ${width}
${prefix}13 n16 vclk2 n17 vss ${nmos} ${width}
${prefix}14 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}15 n23 vclk1 vss vss ${nmos} ${width}
${prefix}16 n21 vclk2 vss vss ${nmos} ${width}
${prefix}17 n19 n17 ib1 vss ${nmos} ${width}
${prefix}18 n27 vss ib1 vss ${nmos} ${width}
${prefix}19 vcont1 vb2 n29 vss ${nmos} ${width}
${prefix}20 n18 vb2 n30 vss ${nmos} ${width}
${prefix}21 n22 vclk1 vss vss ${nmos} ${width}
${prefix}22 n20 vclk2 vss vss ${nmos} ${width}
${prefix}23 n26 n24 ib2 vss ${nmos} ${width}
${prefix}24 n28 vss ib2 vss ${nmos} ${width}
${prefix}25 n16 vclk1 vss vss ${nmos} ${width}
${prefix}26 n15 vclk2 vss vss ${nmos} ${width}
${prefix}27 n29 n18 vss vss ${nmos} ${width}
${prefix}28 n30 n18 vss vss ${nmos} ${width}
${prefix}29 vout1 vb5 n31 vss ${nmos} ${width}
${prefix}30 n25 vb5 n32 vss ${nmos} ${width}
${prefix}31 n31 n25 vss vss ${nmos} ${width}
${prefix}32 n32 n25 vss vss ${nmos} ${width}
${prefix}33 n19 vb3 vdd vdd ${pmos} ${mir}
${prefix}34 n27 vb3 vdd vdd ${pmos} ${mir}
${prefix}35 vcont1 vb1 n19 vdd ${pmos} ${mir}
${prefix}36 n18 vb1 n27 vdd ${pmos} ${mir}
${prefix}37 n26 vb6 vdd vdd ${pmos} ${mir}
${prefix}38 n28 vb6 vdd vdd ${pmos} ${mir}
${prefix}39 vout1 vb4 n26 vdd ${pmos} ${mir}
${prefix}40 n25 vb4 n28 vdd ${pmos} ${mir}
.ends sky_at_0797
