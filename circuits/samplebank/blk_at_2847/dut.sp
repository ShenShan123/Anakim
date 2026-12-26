* Adapted from Analog Circuits SKY130. analogtobi_2847, core. See docs/blocks.md.
.subckt blk_at_2847 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n10 n11 n12 vss ${nmos} ${width}
${prefix}3 n12 n8 vss vss ${nmos} ${width}
${prefix}4 n10 n14 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 n14 n16 vdd ${pmos} ${mir}
${prefix}6 n16 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n8 n8 vss vss ${nmos} ${width}
${prefix}9 vb1 n9 vss vss ${nmos} ${width}
${prefix}10 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}13 n9 vb2 vdd vdd ${pmos} ${mir}
R14 n13 vss 10k
${prefix}15 n9 n9 vss vss ${nmos} ${width}
${prefix}16 vb2 n9 n13 vss ${nmos} ${width}
${prefix}17 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}18 n10 vclk2 n11 vss ${nmos} ${width}
C19 n11 vout1 1p
C20 n10 vss 1p
.ends blk_at_2847
