* Adapted from Analog Circuits SKY130. analogtobi_3427, clock. See docs/blocks.md.
.subckt blk_at_3427_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n20 n12 n15 ${pmos} ${mir}
${prefix}2 n13 vss n12 n15 ${pmos} ${mir}
${prefix}3 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 n17 vss ${nmos} ${width}
${prefix}5 n13 n14 n16 vss ${nmos} ${width}
${prefix}6 n17 n13 vss vss ${nmos} ${width}
${prefix}7 n16 n13 vss vss ${nmos} ${width}
${prefix}8 n10 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n21 n11 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n21 vdd vdd ${pmos} ${mir}
${prefix}13 n21 n21 vdd vdd ${pmos} ${mir}
R14 n9 vss 10k
R15 vdd n11 10k
${prefix}16 n11 n11 n9 vss ${nmos} ${width}
${prefix}17 vin1 n22 n18 vss ${nmos} ${width}
${prefix}18 n19 n23 n20 vss ${nmos} ${width}
${prefix}19 n19 n22 vss vss ${nmos} ${width}
${prefix}20 n18 n23 vss vss ${nmos} ${width}
C21 n20 vout1 1p
C22 n19 n18 1p
${prefix}23 vss n7 n22 vss ${nmos} ${width}
${prefix}24 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n22 vdd ${pmos} ${mir}
${prefix}27 vss n8 n23 vss ${nmos} ${width}
${prefix}28 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n8 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n8 n23 vdd ${pmos} ${mir}
.ends blk_at_3427_clock
