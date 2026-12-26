* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3440 vb1 vb2 vb3 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vss
${prefix}1 n19 vb1 n27 vdd ${pmos} ${mir}
${prefix}2 n21 vb1 n26 vdd ${pmos} ${mir}
${prefix}3 n16 vb1 n25 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n24 vdd ${pmos} ${mir}
${prefix}5 n27 n19 vdd vdd ${pmos} ${mir}
${prefix}6 n26 n21 vdd vdd ${pmos} ${mir}
${prefix}7 n25 n19 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n21 vdd vdd ${pmos} ${mir}
${prefix}9 n16 n17 n23 vss ${nmos} ${width}
${prefix}10 vout1 n17 n22 vss ${nmos} ${width}
${prefix}11 n21 n31 n20 vss ${nmos} ${width}
${prefix}12 n19 vout1 n20 vss ${nmos} ${width}
${prefix}13 n20 vb2 vss vss ${nmos} ${width}
${prefix}14 n23 n16 vss vss ${nmos} ${width}
${prefix}15 n22 n16 vss vss ${nmos} ${width}
${prefix}16 n28 n17 vss vss ${nmos} ${width}
${prefix}17 n17 n17 n28 vss ${nmos} ${width}
${prefix}18 n17 n18 vdd vdd ${pmos} ${mir}
${prefix}19 n13 n14 vb3 vss ${nmos} ${width}
${prefix}20 n15 n12 n13 vss ${nmos} ${width}
${prefix}21 n14 n14 n13 vss ${nmos} ${width}
${prefix}22 n12 n12 n15 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n18 n15 vss vss ${nmos} ${width}
${prefix}25 n14 n18 vdd vdd ${pmos} ${mir}
${prefix}26 n12 n18 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n18 vdd vdd ${pmos} ${mir}
${prefix}28 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}29 n35 vclk3 vss vss ${nmos} ${width}
${prefix}30 n32 vclk2 vss vss ${nmos} ${width}
${prefix}31 n35 vclk4 vout1 vss ${nmos} ${width}
${prefix}32 n32 vclk1 vout1 vout1 ${nmos} ${width}
${prefix}33 vin1 vclk2 n33 vss ${nmos} ${width}
${prefix}34 n33 vclk1 vss vss ${nmos} ${width}
${prefix}35 vin2 vclk2 n34 vss ${nmos} ${width}
${prefix}36 n30 vclk2 vss vss ${nmos} ${width}
${prefix}37 n30 vclk1 vss vss ${nmos} ${width}
${prefix}38 n31 vclk4 n29 vss ${nmos} ${width}
${prefix}39 n34 vclk1 vss vss ${nmos} ${width}
${prefix}40 n29 vclk3 vss vss ${nmos} ${width}
C41 n35 vout1 1p
C42 vout1 n32 1p
C43 vout1 n33 1p
C44 n30 n31 1p
C45 n31 n34 1p
C46 vss n29 1p
.ends sky_at_3440
