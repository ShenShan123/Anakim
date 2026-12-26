* Adapted from Analog Circuits SKY130. analogtobi_2726, core. See docs/blocks.md.
.subckt blk_at_2726 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n14 n14 vss vss ${nmos} ${width}
${prefix}2 vout1 n14 vss vss ${nmos} ${width}
${prefix}3 n12 vss n11 vss ${nmos} ${width}
${prefix}4 n9 n10 n11 vss ${nmos} ${width}
${prefix}5 n11 n7 vss vss ${nmos} ${width}
${prefix}6 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 vb1 n13 vss vss ${nmos} ${width}
${prefix}12 n13 n13 vss vss ${nmos} ${width}
${prefix}13 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n13 n8 vdd vdd ${pmos} ${mir}
R16 vdd n13 10k
R17 n8 vss 10k
${prefix}18 n8 n8 n13 vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}20 n9 vclk2 n10 vss ${nmos} ${width}
C21 n10 vout1 1p
C22 n9 vss 1p
.ends blk_at_2726
