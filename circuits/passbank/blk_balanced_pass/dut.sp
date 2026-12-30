* Adapted from Analog Circuits SKY130. analogtobi_2237, core. See docs/blocks.md.
* Balance the sense branches, reduce divider current and parallel the pass element.
.subckt blk_balanced_pass vdd vin1 vout1 vref1 vss
${prefix}1 n12 n12 vss vss ${nmos} ${width}
${prefix}2 n5 n12 vss vss ${nmos} ${width}
${prefix}3 n10 vref1 n9 vss ${nmos} ${width}
${prefix}4 n8 n11 n9 vss ${nmos} ${width}
${prefix}5 n9 n6 vss vss ${nmos} ${width}
${prefix}6 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}7 n5 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 n6 n7 vdd vdd ${pmos} ${mir}
R12 n7 vss 10k
${prefix}13 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}14 vin1 n5 vout1 vout1 ${nmos} ${width} M=24
R15 n8 vss 500k
R16 n11 vss 200k
R17 vout1 n11 10k
C18 n5 vss 100f
Rbalance n10 vss 500k
.ends blk_balanced_pass
