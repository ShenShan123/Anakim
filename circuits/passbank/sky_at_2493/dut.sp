* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2493 vb1 vb2 vb3 vb4 vb5 vb6 vin1 vout1 vref1 vss
${prefix}1 n26 vref1 n18 n22 ${pmos} ${mir}
${prefix}2 n27 n30 n18 n22 ${pmos} ${mir}
${prefix}3 n18 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}4 n19 vb2 n24 vin1 ${pmos} ${mir}
${prefix}5 n31 vb2 n23 vin1 ${pmos} ${mir}
${prefix}6 n24 n19 vin1 vin1 ${pmos} ${mir}
${prefix}7 n23 n19 vin1 vin1 ${pmos} ${mir}
${prefix}8 n27 n14 vss vss ${nmos} ${width}
${prefix}9 n26 n14 vss vss ${nmos} ${width}
${prefix}10 n19 n15 n27 vss ${nmos} ${width}
${prefix}11 n31 n15 n26 vss ${nmos} ${width}
${prefix}12 n15 n15 n14 vss ${nmos} ${width}
${prefix}13 n14 n14 vss vss ${nmos} ${width}
${prefix}14 n15 n16 vin1 vin1 ${pmos} ${mir}
${prefix}15 n11 n12 vb3 vss ${nmos} ${width}
${prefix}16 n13 n10 n11 vss ${nmos} ${width}
${prefix}17 n12 n12 n11 vss ${nmos} ${width}
${prefix}18 n10 n10 n13 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n16 n13 vss vss ${nmos} ${width}
${prefix}21 n12 n16 vin1 vin1 ${pmos} ${mir}
${prefix}22 n10 n16 vin1 vin1 ${pmos} ${mir}
${prefix}23 vb3 n16 vin1 vin1 ${pmos} ${mir}
${prefix}24 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}25 vout1 n29 vin1 vin1 ${pmos} ${mir}
${prefix}26 n29 n28 vin1 vin1 ${pmos} ${mir}
${prefix}27 n28 n28 vin1 vin1 ${pmos} ${mir}
${prefix}28 n25 n25 vin1 vin1 ${pmos} ${mir}
${prefix}29 n21 n21 vin1 vin1 ${pmos} ${mir}
${prefix}30 n20 n21 vin1 vin1 ${pmos} ${mir}
${prefix}31 n17 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}32 n29 n17 vss vss ${nmos} ${width}
${prefix}33 n28 n31 vss vss ${nmos} ${width}
${prefix}34 n24 vb5 vss vss ${nmos} ${width}
${prefix}35 n21 vb6 n24 vss ${nmos} ${width}
${prefix}36 n25 n20 n24 vss ${nmos} ${width}
${prefix}37 n20 n31 vss vss ${nmos} ${width}
${prefix}38 n17 n17 vss vss ${nmos} ${width}
${prefix}39 n17 n31 vss vss ${nmos} ${width}
C40 vout1 n30 1p
C41 vout1 n31 1p
C42 n31 n20 1p
R43 n30 vss 10k
R44 vout1 n30 10k
.ends sky_at_2493
