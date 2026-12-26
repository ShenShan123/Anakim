* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3443 vb1 vb2 vb3 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vss
${prefix}1 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}2 n14 n13 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n15 vdd ${pmos} ${mir}
${prefix}4 n13 vb1 n14 vdd ${pmos} ${mir}
${prefix}5 n18 vout1 n19 n22 ${pmos} ${mir}
${prefix}6 n20 n29 n19 n22 ${pmos} ${mir}
${prefix}7 n19 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n23 n18 vss vss ${nmos} ${width}
${prefix}9 n24 n20 vss vss ${nmos} ${width}
${prefix}10 n25 n18 vss vss ${nmos} ${width}
${prefix}11 n21 n20 vss vss ${nmos} ${width}
${prefix}12 vout1 n16 n23 vss ${nmos} ${width}
${prefix}13 n13 n16 n24 vss ${nmos} ${width}
${prefix}14 n18 n16 n25 vss ${nmos} ${width}
${prefix}15 n20 n16 n21 vss ${nmos} ${width}
${prefix}16 n26 n16 vss vss ${nmos} ${width}
${prefix}17 n16 n16 n26 vss ${nmos} ${width}
${prefix}18 n16 n17 vdd vdd ${pmos} ${mir}
${prefix}19 n17 vb3 vss vss ${nmos} ${width}
${prefix}20 n12 vb3 vss vss ${nmos} ${width}
${prefix}21 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n17 vdd vdd ${pmos} ${mir}
R23 vb3 n12 10k
${prefix}24 n33 vclk3 vss vss ${nmos} ${width}
${prefix}25 n30 vclk2 vss vss ${nmos} ${width}
${prefix}26 n33 vclk4 vout1 vss ${nmos} ${width}
${prefix}27 n30 vclk1 vout1 vout1 ${nmos} ${width}
${prefix}28 vin1 vclk2 n31 vss ${nmos} ${width}
${prefix}29 n31 vclk1 vss vss ${nmos} ${width}
${prefix}30 vin2 vclk2 n32 vss ${nmos} ${width}
${prefix}31 n28 vclk2 vss vss ${nmos} ${width}
${prefix}32 n28 vclk1 vss vss ${nmos} ${width}
${prefix}33 n29 vclk4 n27 vss ${nmos} ${width}
${prefix}34 n32 vclk1 vss vss ${nmos} ${width}
${prefix}35 n27 vclk3 vss vss ${nmos} ${width}
C36 n33 vout1 1p
C37 vout1 n30 1p
C38 vout1 n31 1p
C39 n28 n29 1p
C40 n29 n32 1p
C41 vss n27 1p
.ends sky_at_3443
