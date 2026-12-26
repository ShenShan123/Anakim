* Adapted from Analog Circuits SKY130. analogtobi_3110, clock. See docs/blocks.md.
.subckt blk_at_3110_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n16 n12 n10 vss ${nmos} ${width}
${prefix}2 vout1 n12 n11 vss ${nmos} ${width}
${prefix}3 n11 n16 vss vss ${nmos} ${width}
${prefix}4 n10 n16 vss vss ${nmos} ${width}
${prefix}5 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n15 n15 n18 ${pmos} ${mir}
${prefix}7 n16 vss n15 n18 ${pmos} ${mir}
${prefix}8 n19 n12 vss vss ${nmos} ${width}
${prefix}9 n12 n12 n19 vss ${nmos} ${width}
${prefix}10 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}11 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 n13 vdd vdd ${pmos} ${mir}
R13 n17 vss 10k
${prefix}14 vb2 vb2 vss vss ${nmos} ${width}
${prefix}15 n13 vb2 n17 vss ${nmos} ${width}
${prefix}16 vin1 n20 n14 vss ${nmos} ${width}
${prefix}17 n14 n21 n15 vss ${nmos} ${width}
C18 n15 vout1 1p
C19 n14 vss 1p
${prefix}20 vss n8 n20 vss ${nmos} ${width}
${prefix}21 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 n8 vclk1 vss vss ${nmos} ${width}
${prefix}23 vdd n8 n20 vdd ${pmos} ${mir}
${prefix}24 vss n9 n21 vss ${nmos} ${width}
${prefix}25 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}26 n9 vclk2 vss vss ${nmos} ${width}
${prefix}27 vdd n9 n21 vdd ${pmos} ${mir}
.ends blk_at_3110_clock
