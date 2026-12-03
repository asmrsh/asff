#[unsafe(no_mangle)]
pub fn asff_wrong_question_mark_context(input: Option<u32>) -> Option<u32> {
    let number = input?;
    number.checked_add(1)
}
