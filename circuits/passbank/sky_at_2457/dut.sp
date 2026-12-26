* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2457 vb1 vb2 vb3 vb4 vb5 vb6 vin1 vout1 vref1 vss
${prefix}1 n18 vb1 n29 vin1 ${pmos} ${mir}
${prefix}2 n21 vb1 n28 vin1 ${pmos} ${mir}
${prefix}3 n14 vb1 n27 vin1 ${pmos} ${mir}
${prefix}4 n31 vb1 n26 vin1 ${pmos} ${mir}
${prefix}5 n29 n18 vin1 vin1 ${pmos} ${mir}
${prefix}6 n28 n21 vin1 vin1 ${pmos} ${mir}
${prefix}7 n27 n18 vin1 vin1 ${pmos} ${mir}
${prefix}8 n26 n21 vin1 vin1 ${pmos} ${mir}
${prefix}9 n14 n15 n25 vss ${nmos} ${width}
${prefix}10 n31 n15 n24 vss ${nmos} ${width}
${prefix}11 n21 n30 n19 vss ${nmos} ${width}
${prefix}12 n18 vref1 n19 vss ${nmos} ${width}
${prefix}13 n19 vb2 vss vss ${nmos} ${width}
${prefix}14 n25 n14 vss vss ${nmos} ${width}
${prefix}15 n24 n14 vss vss ${nmos} ${width}
${prefix}16 n32 n15 vss vss ${nmos} ${width}
${prefix}17 n15 n15 n32 vss ${nmos} ${width}
${prefix}18 n15 n16 vin1 vin1 ${pmos} ${mir}
${prefix}19 n11 n12 vb3 vss ${nmos} ${width}
${prefix}20 n13 n10 n11 vss ${nmos} ${width}
${prefix}21 n12 n12 n11 vss ${nmos} ${width}
${prefix}22 n10 n10 n13 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n16 n13 vss vss ${nmos} ${width}
${prefix}25 n12 n16 vin1 vin1 ${pmos} ${mir}
${prefix}26 n10 n16 vin1 vin1 ${pmos} ${mir}
${prefix}27 vb3 n16 vin1 vin1 ${pmos} ${mir}
${prefix}28 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}29 vout1 n28 vin1 vin1 ${pmos} ${mir}
${prefix}30 n28 n26 vin1 vin1 ${pmos} ${mir}
${prefix}31 n26 n26 vin1 vin1 ${pmos} ${mir}
${prefix}32 n23 n23 vin1 vin1 ${pmos} ${mir}
${prefix}33 n20 n20 vin1 vin1 ${pmos} ${mir}
${prefix}34 n19 n20 vin1 vin1 ${pmos} ${mir}
${prefix}35 n17 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}36 n28 n17 vss vss ${nmos} ${width}
${prefix}37 n26 n31 vss vss ${nmos} ${width}
${prefix}38 n22 vb5 vss vss ${nmos} ${width}
${prefix}39 n20 vb6 n22 vss ${nmos} ${width}
${prefix}40 n23 n19 n22 vss ${nmos} ${width}
${prefix}41 n19 n31 vss vss ${nmos} ${width}
${prefix}42 n17 n17 vss vss ${nmos} ${width}
${prefix}43 n17 n31 vss vss ${nmos} ${width}
C44 vout1 n30 1p
C45 vout1 n31 1p
C46 n31 n19 1p
R47 n30 vss 10k
R48 vout1 n30 10k
.ends sky_at_2457
