* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1049 vclk1 vclk2 vdd vin1 vin2 vout1 vref1 vref2 vss
${prefix}1 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}2 n27 n17 vdd vdd ${pmos} ${mir}
${prefix}3 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}4 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}5 n23 n19 vdd vdd ${pmos} ${mir}
${prefix}6 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n26 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n21 vclk2 n21 vdd ${pmos} ${mir}
${prefix}10 n10 vclk2 n10 vdd ${pmos} ${mir}
${prefix}11 n21 vclk1 n18 vdd ${pmos} ${mir}
${prefix}12 n10 vclk1 n25 vdd ${pmos} ${mir}
${prefix}13 vout1 vref2 vdd vdd ${pmos} ${mir}
${prefix}14 n24 n18 vdd vdd ${pmos} ${mir}
${prefix}15 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}16 n25 n18 vdd vdd ${pmos} ${mir}
${prefix}17 n18 n25 vdd vdd ${pmos} ${mir}
${prefix}18 n25 n25 vdd vdd ${pmos} ${mir}
${prefix}19 n9 n25 vdd vdd ${pmos} ${mir}
${prefix}20 n22 n27 vss vss ${nmos} ${width}
${prefix}21 n27 n27 vss vss ${nmos} ${width}
${prefix}22 n11 n29 vss vss ${nmos} ${width}
${prefix}23 n20 n20 n22 n22 ${nmos} ${width}
${prefix}24 n17 n20 n11 n11 ${nmos} ${width}
${prefix}25 n12 vref1 n11 n11 ${nmos} ${width}
${prefix}26 n14 n29 vss vss ${nmos} ${width}
${prefix}27 n16 n29 vss vss ${nmos} ${width}
${prefix}28 n19 vin2 n14 n16 ${nmos} ${width}
${prefix}29 n13 vin1 n14 n16 ${nmos} ${width}
${prefix}30 vdd vref2 n16 n16 ${nmos} ${width}
${prefix}31 vout1 n24 vss vss ${nmos} ${width}
${prefix}32 n24 n9 vss vss ${nmos} ${width}
${prefix}33 n15 n27 vss vss ${nmos} ${width}
${prefix}34 n9 n9 vss vss ${nmos} ${width}
${prefix}35 n18 n21 n15 n28 ${nmos} ${width}
${prefix}36 n25 n10 n15 n28 ${nmos} ${width}
R37 n23 vss 10k
R38 n26 vss 10k
C39 vdd n17 1p
C40 n21 n23 1p
C41 n10 n26 1p
.ends sky_at_1049
