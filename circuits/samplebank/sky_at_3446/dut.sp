* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3446 vb1 vb2 vb3 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vss
${prefix}1 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}2 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n16 vdd ${pmos} ${mir}
${prefix}4 n13 vb1 n15 vdd ${pmos} ${mir}
${prefix}5 n19 vout1 n20 n23 ${pmos} ${mir}
${prefix}6 n21 n30 n20 n23 ${pmos} ${mir}
${prefix}7 n20 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n19 vss vss ${nmos} ${width}
${prefix}9 n25 n21 vss vss ${nmos} ${width}
${prefix}10 n26 n19 vss vss ${nmos} ${width}
${prefix}11 n22 n21 vss vss ${nmos} ${width}
${prefix}12 vout1 n17 n24 vss ${nmos} ${width}
${prefix}13 n13 n17 n25 vss ${nmos} ${width}
${prefix}14 n19 n17 n26 vss ${nmos} ${width}
${prefix}15 n21 n17 n22 vss ${nmos} ${width}
${prefix}16 n27 n17 vss vss ${nmos} ${width}
${prefix}17 n17 n17 n27 vss ${nmos} ${width}
${prefix}18 n17 n18 vdd vdd ${pmos} ${mir}
${prefix}19 n14 n15 vb3 vss ${nmos} ${width}
${prefix}20 n16 n12 n14 vss ${nmos} ${width}
${prefix}21 n15 n15 n14 vss ${nmos} ${width}
${prefix}22 n12 n12 n16 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n18 n16 vss vss ${nmos} ${width}
${prefix}25 n15 n18 vdd vdd ${pmos} ${mir}
${prefix}26 n12 n18 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n18 vdd vdd ${pmos} ${mir}
${prefix}28 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}29 n34 vclk3 vss vss ${nmos} ${width}
${prefix}30 n31 vclk2 vss vss ${nmos} ${width}
${prefix}31 n34 vclk4 vout1 vss ${nmos} ${width}
${prefix}32 n31 vclk1 vout1 vout1 ${nmos} ${width}
${prefix}33 vin1 vclk2 n32 vss ${nmos} ${width}
${prefix}34 n32 vclk1 vss vss ${nmos} ${width}
${prefix}35 vin2 vclk2 n33 vss ${nmos} ${width}
${prefix}36 n29 vclk2 vss vss ${nmos} ${width}
${prefix}37 n29 vclk1 vss vss ${nmos} ${width}
${prefix}38 n30 vclk4 n28 vss ${nmos} ${width}
${prefix}39 n33 vclk1 vss vss ${nmos} ${width}
${prefix}40 n28 vclk3 vss vss ${nmos} ${width}
C41 n34 vout1 1p
C42 vout1 n31 1p
C43 vout1 n32 1p
C44 n29 n30 1p
C45 n30 n33 1p
C46 vss n28 1p
.ends sky_at_3446
