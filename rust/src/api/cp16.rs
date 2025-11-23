use cp16::cp_16_generator::CP16Generator;
use rodio::{Sink, Source};

struct SampleFormatConverter<I> {
    iter: I,
    sample_rate: u32,
}

impl<I: Iterator<Item = i16>> Iterator for SampleFormatConverter<I> {
    type Item = f32;

    fn next(&mut self) -> Option<Self::Item> {
        self.iter
            .next()
            .map(|sample| sample as f32 / i16::MAX as f32)
    }
}

impl<I: Iterator<Item = i16>> Source for SampleFormatConverter<I> {
    fn channels(&self) -> u16 {
        1
    }

    fn sample_rate(&self) -> u32 {
        self.sample_rate
    }

    fn total_duration(&self) -> Option<std::time::Duration> {
        None
    }

    fn current_span_len(&self) -> Option<usize> {
        None
    }
}

pub fn play_cp_16(
    text: String,
    start_freq: u32,
    step: u32,
    sample_rate: u32,
    is_vertical_display_on_waterfall: bool,
    time_per_font: f64,
    is_reverse: bool,
) -> Result<(), String> {
    let iter = match CP16Generator::new(
        text,
        start_freq,
        step,
        sample_rate,
        is_vertical_display_on_waterfall,
        time_per_font,
        is_reverse,
    ) {
        Ok(d) => d,
        Err(_) => {
            return Err("Provided start freq and step exceed the maximum frequency limit specified by sample rate".to_owned());
        }
    };
    let sample = SampleFormatConverter { iter, sample_rate };

    let stream_handle = match rodio::OutputStreamBuilder::open_default_stream() {
        Ok(s) => s,
        Err(_) => {
            eprintln!(
                "Default output device not found or stream failed to create, program will exit."
            );
            return Ok(());
        }
    };

    let sink = Sink::connect_new(&stream_handle.mixer());
    sink.append(sample);
    sink.sleep_until_end();
    Ok(())
}

#[flutter_rust_bridge::frb(init)]
pub fn init_app() {
    // Default utilities - feel free to customize
    flutter_rust_bridge::setup_default_user_utils();
}

#[cfg(target_os = "android")]
#[no_mangle]
pub extern "C" fn JNI_OnLoad(vm: jni::JavaVM, res: *mut std::os::raw::c_void) -> jni::sys::jint {
    use std::ffi::c_void;

    let vm = vm.get_java_vm_pointer() as *mut c_void;
    unsafe {
        ndk_context::initialize_android_context(vm, res);
    }
    jni::JNIVersion::V6.into()
}
