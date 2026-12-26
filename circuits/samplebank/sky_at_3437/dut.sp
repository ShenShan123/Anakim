* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3437 vb1 vb2 vb3 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vss
${prefix}1 n16 vb1 n24 vdd ${pmos} ${mir}
${prefix}2 n18 vb1 n23 vdd ${pmos} ${mir}
${prefix}3 n13 vb1 n22 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n21 vdd ${pmos} ${mir}
${prefix}5 n24 n16 vdd vdd ${pmos} ${mir}
${prefix}6 n23 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n18 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n14 n20 vss ${nmos} ${width}
${prefix}10 vout1 n14 n19 vss ${nmos} ${width}
${prefix}11 n18 n28 n17 vss ${nmos} ${width}
${prefix}12 n16 vout1 n17 vss ${nmos} ${width}
${prefix}13 n17 vb2 vss vss ${nmos} ${width}
${prefix}14 n20 n13 vss vss ${nmos} ${width}
${prefix}15 n19 n13 vss vss ${nmos} ${width}
${prefix}16 n25 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n25 vss ${nmos} ${width}
${prefix}18 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}19 n15 vb3 vss vss ${nmos} ${width}
${prefix}20 n12 vb3 vss vss ${nmos} ${width}
${prefix}21 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n15 vdd vdd ${pmos} ${mir}
R23 vb3 n12 10k
${prefix}24 n32 vclk3 vss vss ${nmos} ${width}
${prefix}25 n29 vclk2 vss vss ${nmos} ${width}
${prefix}26 n32 vclk4 vout1 vss ${nmos} ${width}
${prefix}27 n29 vclk1 vout1 vout1 ${nmos} ${width}
${prefix}28 vin1 vclk2 n30 vss ${nmos} ${width}
${prefix}29 n30 vclk1 vss vss ${nmos} ${width}
${prefix}30 vin2 vclk2 n31 vss ${nmos} ${width}
${prefix}31 n27 vclk2 vss vss ${nmos} ${width}
${prefix}32 n27 vclk1 vss vss ${nmos} ${width}
${prefix}33 n28 vclk4 n26 vss ${nmos} ${width}
${prefix}34 n31 vclk1 vss vss ${nmos} ${width}
${prefix}35 n26 vclk3 vss vss ${nmos} ${width}
C36 n32 vout1 1p
C37 vout1 n29 1p
C38 vout1 n30 1p
C39 n27 n28 1p
C40 n28 n31 1p
C41 vss n26 1p
.ends sky_at_3437
