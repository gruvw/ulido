#ifndef RUNNER_APP_NAME_H_
#define RUNNER_APP_NAME_H_

// Also used by Windows as the name of the folder containing the data of the
// application, it has to be different for each channel.
#if defined(ULIDO_DEV)
#define APP_NAME "Dev Ulido"
#elif defined(ULIDO_BETA)
#define APP_NAME "Beta Ulido"
#else
#define APP_NAME "Ulido"
#endif

#endif  // RUNNER_APP_NAME_H_
