* Adapted from Analog Circuits SKY130. analoggym_vref_dual_output_subthreshold_vref, core. See docs/blocks.md.
.subckt blk_analoggym_vref_dual_output_subthreshold_vref vdd vout1 vss
${prefix}1 n3 n3 vdd vdd ${pmos} ${mir}
${prefix}2 n4 n3 vdd vdd ${pmos} ${mir}
${prefix}3 n5 n3 vdd vdd ${pmos} ${mir}
${prefix}4 n4 n4 vout1 vss ${nmos} ${width}
${prefix}5 n3 vout1 vss vss ${nmos} ${width}
${prefix}6 n5 n5 vss vss ${nmos} ${width}
${prefix}7 vout1 n4 vss vss ${nmos} ${width}
C8 n5 vss 1p
C9 vout1 vss 1p
.ends blk_analoggym_vref_dual_output_subthreshold_vref
