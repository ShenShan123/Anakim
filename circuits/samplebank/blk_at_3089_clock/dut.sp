* Adapted from Analog Circuits SKY130. analogtobi_3089, clock. See docs/blocks.md.
.subckt blk_at_3089_clock vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n15 vss ${nmos} ${width}
${prefix}2 n17 n16 n15 vss ${nmos} ${width}
${prefix}3 n15 vb1 vss vss ${nmos} ${width}
${prefix}4 n17 n13 n12 vdd ${pmos} ${mir}
${prefix}5 vout1 n13 n11 vdd ${pmos} ${mir}
${prefix}6 n11 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n14 vss vss ${nmos} ${width}
${prefix}9 n13 n13 vb2 vdd ${pmos} ${mir}
${prefix}10 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}11 vb3 vb3 vdd vdd ${pmos} ${mir}
${prefix}12 n14 vb3 vdd vdd ${pmos} ${mir}
R13 n18 vss 10k
${prefix}14 n14 n14 vss vss ${nmos} ${width}
${prefix}15 vb3 n14 n18 vss ${nmos} ${width}
${prefix}16 vin1 n19 n15 vss ${nmos} ${width}
${prefix}17 n15 n20 n16 vss ${nmos} ${width}
C18 n16 vout1 1p
C19 n15 vss 1p
${prefix}20 vss n9 n19 vss ${nmos} ${width}
${prefix}21 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 n9 vclk1 vss vss ${nmos} ${width}
${prefix}23 vdd n9 n19 vdd ${pmos} ${mir}
${prefix}24 vss n10 n20 vss ${nmos} ${width}
${prefix}25 n10 vclk2 vdd vdd ${pmos} ${mir}
${prefix}26 n10 vclk2 vss vss ${nmos} ${width}
${prefix}27 vdd n10 n20 vdd ${pmos} ${mir}
.ends blk_at_3089_clock
