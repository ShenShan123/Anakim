* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2475 vb1 vb2 vb3 vb4 vb5 vb6 vin1 vout1 vref1 vss
${prefix}1 n25 n19 vss vss ${nmos} ${width}
${prefix}2 n22 n19 vss vss ${nmos} ${width}
${prefix}3 n19 n16 n25 vss ${nmos} ${width}
${prefix}4 n30 n16 n22 vss ${nmos} ${width}
${prefix}5 n26 n29 n14 vss ${nmos} ${width}
${prefix}6 n24 vref1 n14 vss ${nmos} ${width}
${prefix}7 n14 n15 vss vss ${nmos} ${width}
${prefix}8 n19 vb2 n24 vin1 ${pmos} ${mir}
${prefix}9 n30 vb2 n26 vin1 ${pmos} ${mir}
${prefix}10 n26 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}11 n24 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}12 n16 n16 n15 vss ${nmos} ${width}
${prefix}13 n15 n15 vss vss ${nmos} ${width}
${prefix}14 n16 n17 vin1 vin1 ${pmos} ${mir}
${prefix}15 n11 n12 vb3 vss ${nmos} ${width}
${prefix}16 n13 n10 n11 vss ${nmos} ${width}
${prefix}17 n12 n12 n11 vss ${nmos} ${width}
${prefix}18 n10 n10 n13 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n17 n13 vss vss ${nmos} ${width}
${prefix}21 n12 n17 vin1 vin1 ${pmos} ${mir}
${prefix}22 n10 n17 vin1 vin1 ${pmos} ${mir}
${prefix}23 vb3 n17 vin1 vin1 ${pmos} ${mir}
${prefix}24 n17 n17 vin1 vin1 ${pmos} ${mir}
${prefix}25 vout1 n28 vin1 vin1 ${pmos} ${mir}
${prefix}26 n28 n27 vin1 vin1 ${pmos} ${mir}
${prefix}27 n27 n27 vin1 vin1 ${pmos} ${mir}
${prefix}28 n24 n24 vin1 vin1 ${pmos} ${mir}
${prefix}29 n21 n21 vin1 vin1 ${pmos} ${mir}
${prefix}30 n20 n21 vin1 vin1 ${pmos} ${mir}
${prefix}31 n18 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}32 n28 n18 vss vss ${nmos} ${width}
${prefix}33 n27 n30 vss vss ${nmos} ${width}
${prefix}34 n23 vb5 vss vss ${nmos} ${width}
${prefix}35 n21 vb6 n23 vss ${nmos} ${width}
${prefix}36 n24 n20 n23 vss ${nmos} ${width}
${prefix}37 n20 n30 vss vss ${nmos} ${width}
${prefix}38 n18 n18 vss vss ${nmos} ${width}
${prefix}39 n18 n30 vss vss ${nmos} ${width}
C40 vout1 n29 1p
C41 vout1 n30 1p
C42 n30 n20 1p
R43 n29 vss 10k
R44 vout1 n29 10k
.ends sky_at_2475
