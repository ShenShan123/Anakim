* Adapted from Analog Circuits SKY130. analogtobi_3412, clock. See docs/blocks.md.
.subckt blk_at_3412_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n21 n12 n16 ${pmos} ${mir}
${prefix}2 n13 vss n12 n16 ${pmos} ${mir}
${prefix}3 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n15 n18 vss ${nmos} ${width}
${prefix}5 n13 n15 n17 vss ${nmos} ${width}
${prefix}6 n18 n13 vss vss ${nmos} ${width}
${prefix}7 n17 n13 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n10 n11 vss vss ${nmos} ${width}
${prefix}10 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}11 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}13 n11 vb2 vdd vdd ${pmos} ${mir}
R14 n14 vss 10k
${prefix}15 n11 n11 vss vss ${nmos} ${width}
${prefix}16 vb2 n11 n14 vss ${nmos} ${width}
${prefix}17 vin1 n22 n19 vss ${nmos} ${width}
${prefix}18 n20 n23 n21 vss ${nmos} ${width}
${prefix}19 n20 n22 vss vss ${nmos} ${width}
${prefix}20 n19 n23 vss vss ${nmos} ${width}
C21 n21 vout1 1p
C22 n20 n19 1p
${prefix}23 vss n8 n22 vss ${nmos} ${width}
${prefix}24 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n8 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n8 n22 vdd ${pmos} ${mir}
${prefix}27 vss n9 n23 vss ${nmos} ${width}
${prefix}28 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n9 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n9 n23 vdd ${pmos} ${mir}
.ends blk_at_3412_clock
