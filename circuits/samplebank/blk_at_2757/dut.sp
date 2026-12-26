* Adapted from Analog Circuits SKY130. analogtobi_2757, core. See docs/blocks.md.
.subckt blk_at_2757 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n16 n11 n12 n15 ${pmos} ${mir}
${prefix}4 n13 vss n12 n15 ${pmos} ${mir}
${prefix}5 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n16 vss vss ${nmos} ${width}
${prefix}7 n14 n13 vss vss ${nmos} ${width}
${prefix}8 n16 n16 vss vss ${nmos} ${width}
${prefix}9 n13 n13 vss vss ${nmos} ${width}
${prefix}10 n8 n9 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n9 vss vss ${nmos} ${width}
${prefix}13 n7 n9 vss vss ${nmos} ${width}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n9 vb1 vdd vdd ${pmos} ${mir}
R16 n9 n7 10k
${prefix}17 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}18 n10 vclk2 n11 vss ${nmos} ${width}
C19 n11 vout1 1p
C20 n10 vss 1p
.ends blk_at_2757
